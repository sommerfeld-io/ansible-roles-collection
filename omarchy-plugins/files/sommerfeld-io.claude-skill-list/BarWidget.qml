import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Bar widget: the custom Claude skills of the user, read from the SKILL.md files
// in ~/.claude/skills. The bar shows the Claude logo; a left click opens a card as
// wide as the screen with the name and short description of every skill, first the
// user's own, then the ones Omarchy ships. A right click refreshes. Managed by
// Ansible (role omarchy-plugins).
BarWidget {
  id: root
  moduleName: "sommerfeld-io.claude-skill-list"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property int maxItems: 200

  // "unknown" until the first check ends, then "ok" or "error".
  property string skillState: "unknown"
  property string errorText: ""
  property var customSkills: []
  property var omarchySkills: []

  property bool popupOpen: false
  property bool refreshPending: false
  // When the last check ended (ms since epoch), 0 before the first one.
  property real lastChecked: 0

  function close() { popupOpen = false }

  function refresh() {
    if (fetchProc.running) refreshPending = true
    else fetchProc.running = true
  }

  function clip(value, max) {
    const s = String(value === undefined || value === null ? "" : value)
    return s.length > max ? s.slice(0, max - 1) + "…" : s
  }

  // The description from the YAML front matter of a SKILL.md: plain, quoted, or a
  // block (`>` or `|`). Continuation lines are indented, so the value ends at the
  // next line that is not. Everything is folded into one line.
  function description(text) {
    const front = String(text || "").match(/^---\r?\n([\s\S]*?)\r?\n---/)
    if (!front) return ""
    const field = front[1].match(/^description:[ \t]*(.*(?:\r?\n(?:[ \t]+.*|[ \t]*(?=\r?\n|$)))*)/m)
    if (!field) return ""
    let value = field[1].replace(/^[>|][+\-0-9]*[ \t]*(?=\r?\n)/, "").replace(/\s+/g, " ").trim()
    if (/^".*"$/.test(value)) value = value.slice(1, -1).replace(/\\(["\\])/g, "$1")
    else if (/^'.*'$/.test(value)) value = value.slice(1, -1).replace(/''/g, "'")
    return value
  }

  // A description says what a skill does first and when Claude should use it
  // after that. Only the first sentence is for people.
  function firstSentence(text) {
    const end = text.search(/[.!?] +(?=[A-Z])/)
    return end < 0 ? text : text.slice(0, end + 1)
  }

  function apply(text) {
    let data
    try {
      data = JSON.parse(text)
    } catch (e) {
      root.skillState = "error"
      root.errorText = "The skills could not be read"
      return
    }
    const skills = (Array.isArray(data) ? data : []).slice(0, root.maxItems).map(function(skill) {
      return {
        name: root.clip(skill && skill.name, 80),
        description: root.clip(root.firstSentence(root.description(skill && skill.text)), 600)
      }
    })
    const fromOmarchy = function(skill) { return /^omarchy(-|$)/.test(skill.name) }
    root.customSkills = skills.filter(function(skill) { return !fromOmarchy(skill) })
    root.omarchySkills = skills.filter(fromOmarchy)
    root.skillState = "ok"
    root.errorText = ""
  }

  // A fixed script. The folder name is the name a skill is called by. Only the start
  // of each file is read, the front matter is at the top. No skills folder means no
  // skills, not an error.
  readonly property string script: [
    'cd "$HOME/.claude/skills" 2>/dev/null || { echo "[]"; exit 0; }',
    'for file in */SKILL.md; do',
    '  [ -f "$file" ] || continue',
    '  head -c 16384 "$file" | jq -Rs --arg name "${file%/SKILL.md}" "{name: \\$name, text: .}" || exit 2',
    'done | jq -cs "sort_by(.name)"'
  ].join("\n")

  Process {
    id: fetchProc
    command: ["sh", "-c", root.script]
    stdout: StdioCollector { id: fetchOut; waitForEnd: true }
    stderr: StdioCollector { id: fetchErr; waitForEnd: true }
    onExited: function(exitCode) {
      root.lastChecked = Date.now()
      if (exitCode === 0) {
        root.apply(fetchOut.text)
      } else {
        root.skillState = "error"
        root.errorText = root.clip((fetchErr.text || "").trim().split("\n").pop() || ("Reading the skills failed with exit code " + exitCode), 160)
      }
      if (root.refreshPending) {
        root.refreshPending = false
        Qt.callLater(root.refresh)
      }
    }
  }

  // Skills change rarely and are local files: read them once for the tooltip and
  // again whenever the card opens. No timer.
  Component.onCompleted: refresh()
  onPopupOpenChanged: if (popupOpen) refresh()

  readonly property string claudeGlyph: "\uEC82" // cod-claude

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    iconComponent: Component {
      Text {
        textFormat: Text.PlainText
        text: root.claudeGlyph
        color: button.foreground
        font.family: button.fontFamily
        font.pixelSize: button.fontSize
      }
    }
    dimmed: root.skillState === "error"
    tooltipText: root.skillState === "error" ? "Claude skills: could not be read"
      : root.skillState === "ok" ? "Claude skills: " + root.customSkills.length + " custom, " + root.omarchySkills.length + " from Omarchy"
      : "Claude skills"
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) root.refresh()
      else root.popupOpen = !root.popupOpen
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    // As wide as the screen allows, and as tall as the skills need.
    contentWidth: popup.fittedContentWidth(popup.availableCardWidth)
    contentHeight: popup.fittedContentHeight(card.implicitHeight)

    Card {
      id: card
      width: parent.width
      height: parent.height
      widget: root
    }
  }
}
