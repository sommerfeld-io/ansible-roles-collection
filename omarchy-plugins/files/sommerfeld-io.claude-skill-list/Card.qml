import QtQuick
import QtQuick.Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// The card the Claude skills bar widget opens: everything it shows comes from
// `widget` (the BarWidget), so the card can also be drawn on its own for a preview.
// The header stays put; the skills scroll when they are taller than the screen.
Item {
  id: card
  required property var widget
  implicitHeight: hero.implicitHeight + Style.space(12) + list.implicitHeight

  // Both lists share one name column, as wide as the longest name.
  readonly property real nameWidth: {
    let longest = 0
    const skills = card.widget.customSkills.concat(card.widget.omarchySkills)
    for (let i = 0; i < skills.length; i++) longest = Math.max(longest, nameMetrics.advanceWidth(skills[i].name))
    return Math.min(Math.ceil(longest) + Style.space(28), card.width * 0.4)
  }

  FontMetrics {
    id: nameMetrics
    font.family: Style.font.family
    font.pixelSize: Style.font.title
    font.bold: true
  }

  component Label: Text {
    textFormat: Text.PlainText
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    elide: Text.ElideRight
  }

  // One skill per row: the name in yellow, then its description, which wraps.
  component SkillList: Column {
    id: skillList
    property var model: []
    width: parent ? parent.width : 0
    spacing: Style.space(10)
    Repeater {
      model: skillList.model
      Row {
        id: skillRow
        required property var modelData
        width: skillList.width
        Label {
          width: card.nameWidth
          rightPadding: Style.space(20)
          text: skillRow.modelData.name
          color: Commons.Color.warning
          font.pixelSize: Style.font.title
          font.bold: true
        }
        Label {
          width: skillRow.width - card.nameWidth
          text: skillRow.modelData.description || "No description"
          opacity: skillRow.modelData.description ? 0.85 : 0.5
          font.pixelSize: Style.font.title
          wrapMode: Text.Wrap
        }
      }
    }
  }

  PanelHero {
    id: hero
    anchors.top: parent.top
    width: parent.width
    title: "Claude skills"
    meta: card.widget.skillState === "ok"
      ? card.widget.customSkills.length + " custom · " + card.widget.omarchySkills.length + " from Omarchy · ~/.claude/skills · checked "
        + new Date(card.widget.lastChecked).toLocaleTimeString(Qt.locale(Commons.I18n.formatLocale), "HH:mm:ss")
      : card.widget.skillState === "error" ? "Refresh failed"
      : "Checking…"
    foreground: Commons.Color.popups.text
    iconComponent: Component {
      Label {
        text: card.widget.claudeGlyph
        font.pixelSize: Style.font.display
      }
    }
  }

  Flickable {
    id: flick
    anchors.top: hero.bottom
    anchors.topMargin: Style.space(12)
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    contentWidth: width
    contentHeight: list.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

    Column {
      id: list
      width: flick.width - (flick.interactive ? Style.space(12) : 0)
      spacing: Style.space(14)

      Label {
        visible: card.widget.skillState === "error"
        width: parent.width
        wrapMode: Text.Wrap
        color: Commons.Color.urgent
        text: card.widget.errorText
      }

      Column {
        visible: card.widget.skillState === "ok"
        width: parent.width
        spacing: Style.space(14)

        PanelSeparator { foreground: Commons.Color.popups.text }
        PanelSectionHeader {
          foreground: Commons.Color.popups.text
          text: "CUSTOM · " + Commons.I18n.formatNumber(card.widget.customSkills.length)
        }
        Label {
          visible: card.widget.customSkills.length === 0
          text: "No custom skills"
          opacity: 0.6
        }
        SkillList { model: card.widget.customSkills }

        PanelSeparator { foreground: Commons.Color.popups.text }
        PanelSectionHeader {
          foreground: Commons.Color.popups.text
          text: "OMARCHY · " + Commons.I18n.formatNumber(card.widget.omarchySkills.length)
        }
        Label {
          visible: card.widget.omarchySkills.length === 0
          text: "No Omarchy skills"
          opacity: 0.6
        }
        SkillList { model: card.widget.omarchySkills }
      }
    }
  }
}
