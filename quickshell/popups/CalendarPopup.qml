import ".."
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: calendarRoot
    anchors.fill: parent

    // shell.qml sizes the popup from these. Change them to resize everything.
    implicitWidth: 460
    implicitHeight: 250

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property var today: clock.date

    // Month currently being viewed
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()
    readonly property int firstWeekday: new Date(viewYear, viewMonth, 1).getDay()

    // 12-hour clock for the left panel
    readonly property int hour12: today.getHours() % 12 === 0 ? 12 : today.getHours() % 12
    readonly property string ampm: today.getHours() >= 12 ? "PM" : "AM"

    function shiftMonth(delta) {
        const d = new Date(viewYear, viewMonth + delta, 1);
        viewYear = d.getFullYear();
        viewMonth = d.getMonth();
    }

    function goToday() {
        viewYear = today.getFullYear();
        viewMonth = today.getMonth();
    }

    // Prev / next arrow button
    component NavArrow: Item {
        id: arrow
        property string glyph: ""
        signal clicked()

        width: 26
        height: 26

        Text {
            anchors.centerIn: parent
            text: arrow.glyph
            color: arrowMouse.containsMouse ? Theme.accent : "#ffffff"
            font.family: "JetBrains Mono"
            font.pixelSize: 18
            }

        MouseArea {
            id: arrowMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: arrow.clicked()
        }
    }

    // ── Far right: weather and to-do ────────────────────────────────
    Item {
        id: side
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 172

        Rectangle {
            id: weather
            width: parent.width
            height: 70

            property string city: cityFile.text().trim()
            property string place: ""
            property string status: ""
            property var now: null
            property var day: null
            property int requestId: 0

            radius: 12
            color: Theme.glassDark
            border.color: "#1affffff"
            border.width: 1

            FileView {
                id: cityFile
                path: Quickshell.env("HOME") + "/.cache/quickshell/city"
                blockLoading: true
                printErrors: false
            }

            Component.onCompleted: load()

            // refresh every 15 minutes while the calendar stays open
            Timer {
                interval: 900000
                running: true
                repeat: true
                onTriggered: weather.load()
            }

            function getJson(url, id, done) {
                const x = new XMLHttpRequest();
                x.onreadystatechange = () => {
                    if (x.readyState !== XMLHttpRequest.DONE || id !== weather.requestId)
                        return;
                    if (x.status === 200)
                        done(JSON.parse(x.responseText));
                    else
                        weather.status = "Can't reach the weather service";
                };
                x.open("GET", url);
                x.send();
            }

            function load() {
                if (city === "") {
                    status = "Click above to set your city";
                    return;
                }
                const id = ++requestId;
                status = "Loading…";
                getJson("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(city), id, geo => {
                    if (!geo.results) {
                        weather.now = null;
                        weather.status = "City not found";
                        return;
                    }
                    const g = geo.results[0];
                    getJson("https://api.open-meteo.com/v1/forecast?latitude=" + g.latitude + "&longitude=" + g.longitude
                            + "&current=temperature_2m,apparent_temperature,weather_code"
                            + "&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max"
                            + "&timezone=auto&forecast_days=1", id, w => {
                        weather.place = g.name;
                        weather.now = w.current;
                        weather.day = w.daily;
                        weather.status = "";
                    });
                });
            }

            // WMO weather codes -> [Nerd Font glyph, description]
            function describe(code) {
                if (code === 0)
                    return ["\uf185", "Clear"];
                if (code <= 2)
                    return ["\uf0c2", "Partly cloudy"];
                if (code === 3)
                    return ["\uf0c2", "Overcast"];
                if (code <= 48)
                    return ["\uf0c2", "Fog"];
                if (code <= 67 || (code >= 80 && code <= 82))
                    return ["\uf043", "Rain"];
                if (code <= 86)
                    return ["\uf2dc", "Snow"];
                return ["\uf0e7", "Thunderstorm"];
            }

            TextInput {
                id: cityInput
                x: 12
                y: 7
                width: parent.width - 24
                text: weather.place || weather.city || "Set city"
                color: activeFocus ? Theme.accent : "#ffffff"
                clip: true
                font.family: "JetBrains Mono"
                font.pixelSize: 11
                font.weight: Font.DemiBold
                
                onActiveFocusChanged: {
                    if (activeFocus)
                        selectAll();
                }
                onAccepted: {
                    weather.city = text.trim();
                    weather.place = "";
                    weather.now = null;
                    cityFile.setText(weather.city);
                    focus = false;
                    weather.load();
                }
            }

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 8
                width: parent.width - 28
                visible: weather.now === null
                text: weather.status
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                color: "#888888"
                font.family: "JetBrains Mono"
                font.pixelSize: 11
            }

            Row {
                x: 12
                y: 25
                spacing: 8
                visible: weather.now !== null

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: weather.now ? weather.describe(weather.now.weather_code)[0] : ""
                    color: Theme.accent
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 18
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: weather.now ? Math.round(weather.now.temperature_2m) + "°C" : ""
                    color: "#ffffff"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 18
                    font.weight: Font.Bold
                }
            }

            Text {
                x: 12
                y: 50
                width: parent.width - 24
                visible: weather.now !== null
                text: weather.now && weather.day ? weather.describe(weather.now.weather_code)[1] + "  ·  " + Math.round(weather.day.temperature_2m_max[0]) + "° / "
                                                   + Math.round(weather.day.temperature_2m_min[0]) + "°" : ""
                elide: Text.ElideRight
                color: "#888888"
                font.family: "JetBrains Mono"
                font.pixelSize: 10
            }
        }

        Rectangle {
            id: todoCard
            anchors.top: weather.bottom
            anchors.topMargin: 8
            anchors.bottom: parent.bottom
            width: parent.width

            radius: 12
            color: Theme.glassDark
            border.color: "#1affffff"
            border.width: 1

            FileView {
                id: file
                path: Quickshell.env("HOME") + "/.cache/quickshell/todo.json"
                blockLoading: true
                printErrors: false
            }

            ListModel {
                id: todos
            }

            Component.onCompleted: {
                try {
                    for (const t of JSON.parse(file.text() || "[]"))
                        todos.append(t);
                } catch (e) {
                    console.warn("Could not read the to-do list:", e);
                }
            }

            function save() {
                const out = [];
                for (let i = 0; i < todos.count; i++)
                    out.push({ "title": todos.get(i).title, "done": todos.get(i).done });
                file.setText(JSON.stringify(out));
            }

            Rectangle {
                id: entry
                x: 8
                y: 8
                width: parent.width - 16
                height: 26
                radius: 10
                color: Theme.glassDark
                border.width: 1
                border.color: input.activeFocus ? Theme.accent : "#1affffff"

                TextInput {
                    id: input
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: "#ffffff"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 12

                    onAccepted: {
                        const title = text.trim();
                        if (title === "")
                            return;
                        todos.insert(0, { "title": title, "done": false });
                        text = "";
                        todoCard.save();
                    }
                }

                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    visible: input.text === "" && !input.activeFocus
                    text: "Add a task"
                    color: "#777777"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 12
                }
            }

            ListView {
                anchors.fill: parent
                anchors.topMargin: 40
                anchors.margins: 8
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: todos

                delegate: Item {
                    id: row

                    required property int index
                    required property string title
                    required property bool done

                    width: ListView.view.width
                    height: 22
                    
                    Text {
                    x: 2
                        width: parent.width - 28
                        anchors.verticalCenter: parent.verticalCenter
                        text: (row.done ? "●  " : "○  ") + row.title
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: row.done ? "#666666" : "#ffffff"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 12
                        font.strikeout: row.done
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            todos.setProperty(row.index, "done", !row.done);
                            todoCard.save();
                        }
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: "×"
                        color: remove.containsMouse ? Theme.accent : "#888888"
                        font.pixelSize: 16

                        MouseArea {
                            id: remove
                            anchors.fill: parent
                            anchors.margins: -6
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                todos.remove(row.index);
                                todoCard.save();
                            }
                        }
                    }
                }
            }
        }
    }

    // ── Middle: calendar panel ───────────────────────────────────────
    Rectangle {
        id: calPanel
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: side.left
        anchors.rightMargin: 12
        color: "transparent"

        // cells stretch to fill the panel
        readonly property real cellW: width / 7
        readonly property real cellH: (height - 26 - 18 - 8) / 6

        Column {
            anchors.fill: parent
            spacing: 4

            // Header: ‹  Month Year  ›
            Item {
                width: parent.width
                height: 26
                
                NavArrow {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "\u2039"
                    onClicked: calendarRoot.shiftMonth(-1)
                }

                Text {
                    anchors.centerIn: parent
                    text: Qt.formatDateTime(new Date(calendarRoot.viewYear, calendarRoot.viewMonth, 1), "MMMM yyyy")
                    color: "#ffffff"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold

                    // click the title to jump back to the current month
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: calendarRoot.goToday()
                    }
                }

                NavArrow {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "\u203a"
                    onClicked: calendarRoot.shiftMonth(1)
                }
            }

            // Weekday labels
            Row {
                Repeater {
                    model: ["S", "M", "T", "W", "T", "F", "S"]

                    delegate: Text {
                        width: calPanel.cellW
                        height: 18
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        color: "#888888"
                        font.family: "JetBrains Mono"
                        font.pixelSize: 10
                        }
                        }
            }

            // Day grid: always 6 rows, adjacent-month days dimmed
            Grid {
                columns: 7
                spacing: 0

                Repeater {
                    model: 42

                    delegate: Item {
                        id: cell

                        readonly property var cellDate: new Date(
                            calendarRoot.viewYear,
                            calendarRoot.viewMonth,
                            1 - calendarRoot.firstWeekday + index
                        )
                        readonly property bool inMonth: cellDate.getMonth() === calendarRoot.viewMonth
                        readonly property bool isToday:
                            cellDate.getFullYear() === calendarRoot.today.getFullYear()
                            && cellDate.getMonth() === calendarRoot.today.getMonth()
                            && cellDate.getDate() === calendarRoot.today.getDate()

                        width: calPanel.cellW
                        height: calPanel.cellH

                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(cell.width, cell.height) - 2
                            height: width
                            radius: width / 2
                            color: cell.isToday ? Theme.accent : "transparent"
                        }

                        Text {
                            anchors.centerIn: parent
                            text: cell.cellDate.getDate()
                            color: cell.isToday ? "#0e0e0e" : (cell.inMonth ? "#ffffff" : "#444444")
                            font.family: "JetBrains Mono"
                            font.pixelSize: 11
                            font.weight: cell.isToday ? Font.Bold : (cell.inMonth ? Font.DemiBold : Font.Normal)
                        }
                    }
                }
            }
        }
    }
}
