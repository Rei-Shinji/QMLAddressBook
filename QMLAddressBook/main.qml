import QtQuick 2.15
import QtQuick.Window 2.15
import Qt.labs.qmlmodels 1.0
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import QtQuick.Dialogs 1.3

Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("Address Book")
    color: dark
    readonly property color primary: "#FABD62"
    readonly property color second: "#272A31"
    readonly property color light: "#BDBBBD"
    readonly property color dark: "#212227"

    ColumnLayout {
        id: columns
        spacing: 10
        anchors.fill: parent
        anchors.margins: 20

        RowLayout {
            Text {
                color: light
                font.pixelSize: 24
                text: qsTr("Address Book")
                Layout.fillWidth: true
            }
            ComboBox {
                model: ["Name", "Address", "Phone"]
                onCurrentTextChanged: {
                    sortTable(currentText)
                }
                palette.button: primary
                palette.buttonText: dark
            }


        }

        RowLayout {
            TableView {
                id: tableView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                property int selectedRow: -1

                model: TableModel {
                    id: tableModel
                    TableModelColumn { display: "Name" }
                    TableModelColumn { display: "Address" }
                    TableModelColumn { display: "Phone" }

                    rows: [
                        { "Name": "Bilbo Baggins", "Address": "Bag End, Hobbiton, The Shire", "Phone": "+1 555 0101" },
                        { "Name": "Gandalf the Grey", "Address": "Wandering Wizard", "Phone": "+1 555 0777" },
                        { "Name": "Thorin Oakenshield", "Address": "Erebor, Lonely Mountain", "Phone": "+1 555 0888" },
                        { "Name": "Smaug the Dragon", "Address": "Lonely Mountain", "Phone": "+1 555 0666" },
                        { "Name": "Gollum", "Address": "Misty Mountains Caves", "Phone": "+1 555 0999" }
                    ]
                }
                columnWidthProvider: function (column) {
                    return tableView.width / 3
                }
                delegate:
                    Rectangle {
                    implicitHeight: 45
                    border.width: 1
                    border.color: dark
                    color: tableView.selectedRow === model.row ? primary : second

                    Text {
                        text: model.display
                        anchors.centerIn: parent
                        anchors.margins: 5
                        color: tableView.selectedRow === model.row ? dark : light
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            tableView.selectedRow = model.row
                        }
                    }
                }
            }
        }
        RowLayout {
            spacing: 10
            TextField {
                id: nameField
                Layout.fillWidth: true
                placeholderText: "Name"

            }
            TextField {
                id: addressField
                Layout.fillWidth: true
                placeholderText: "Address"
            }
            TextField {
                id: phoneField
                Layout.fillWidth: true
                placeholderText: "Phone"
            }
            Button {
                text: "Add"
                palette.button: primary
                palette.buttonText: dark
                onClicked: {
                    if (nameField.text.trim() !== "" &&
                        addressField.text.trim() !== "" &&
                        phoneField.text.trim() !== "") {

                        tableModel.appendRow({
                            "Name": nameField.text,
                            "Address": addressField.text,
                            "Phone": phoneField.text
                        })

                        nameField.text = ""
                        addressField.text = ""
                        phoneField.text = ""
                    } else {
                        errorDialog.open()
                    }
                }
            }
        }
        ColumnLayout {
            RowLayout {
                spacing: 10
                Button {
                    Layout.fillWidth: true
                    text: "Edit"
                    palette.button: primary
                    enabled: tableView.selectedRow >= 0
                    onClicked: {
                        if (tableView.selectedRow >= 0) {
                            editDialog.openForEdit(tableView.selectedRow)
                        }
                    }
                }
                Button {
                    Layout.fillWidth: true
                    text: "Save"
                    palette.button: primary
                    onClicked: saveTable()
                }
                Button {
                    Layout.fillWidth: true
                    text: "Delete"
                    palette.button: primary
                    enabled: tableView.selectedRow >= 0
                    onClicked: {
                        if (tableView.selectedRow >= 0) {
                            tableModel.removeRow(tableView.selectedRow)
                            tableView.selectedRow = -1
                        } else {
                            errorDialog.open()
                        }
                    }
                }
            }
        }
    }

    MessageDialog {
        id: errorDialog
        title: "Error"
        text: "All fields must be filled in!"
        icon: StandardIcon.Critical
        onAccepted: {
            console.log("Error closed")
        }
    }

    Dialog {
        id: editDialog
        title: "Edit Row"
        width: 400

        property int editingRow: -1

        ColumnLayout {
            spacing: 10
            width: parent.width

            Label { text: "Name:" }
            TextField {
                id: nameEdit
                Layout.fillWidth: true
            }
            Label { text: "Address:" }
            TextField {
                id: addressEdit
                Layout.fillWidth: true
            }
            Label { text: "Phone:" }
            TextField {
                id: phoneEdit
                Layout.fillWidth: true
            }
        }

        standardButtons: Dialog.Ok | Dialog.Cancel

        onAccepted: {
            if (editingRow >= 0) {
                tableModel.setRow(editingRow, {
                    "Name": nameEdit.text,
                    "Address": addressEdit.text,
                    "Phone": phoneEdit.text
                })
                tableView.selectedRow = -1
            }
        }

        function openForEdit(row) {
            editingRow = row
            var rowData = tableModel.getRow(row)
            nameEdit.text = rowData.Name
            addressEdit.text = rowData.Address
            phoneEdit.text = rowData.Phone
            open()
        }
    }

    function saveTable() {
        var content = ""
        content += "Name,Address,Phone\n"
        for (var i = 0; i < tableModel.rowCount; i++) {
            var row = tableModel.getRow(i)
            content += '"' + row.Name + '","' + row.Address + '","' + row.Phone + '"\n'
        }

        var filePath = "table_data.txt";
        if (fileManager.saveToFile(filePath, content)) {
            console.log("File saved successfully to " + filePath);
        } else {
            console.log("Failed to save file");
        }
    }

    function sortTable(column) {
        var rows = []

        for (var i = 0; i < tableModel.rowCount; i++) {
            rows.push(tableModel.getRow(i))
        }

        rows.sort(function(a, b) {
            var valueA = a[column].toLowerCase()
            var valueB = b[column].toLowerCase()

            if (valueA < valueB) return -1
            if (valueA > valueB) return 1
            return 0
        })

        tableModel.clear()

        for (var j = 0; j < rows.length; j++) {
            tableModel.appendRow(rows[j])
        }

        tableView.selectedRow = -1
    }
}

