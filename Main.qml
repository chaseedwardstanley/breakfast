import QtQuick
import QtQuick.Window
import RiveQtQuickPlugin 1.0

Window {
    id: scene

    width: 1280
    height: 720
    visible: true
    title: "Cereal Station"
    color: "#1b1224"

    property int debugMakeMs: 10000
    property int cutsceneMs: 2250
    property int cutsceneHoldMs: 2000

    signal cerealRequested(string optionId)
    signal accessoryChanged(string controlId, bool active)
    signal accessoryPulseRequested(string controlId)

    readonly property color paper: "#fff0cd"
    readonly property color ink: "#23182b"

    property string page: "home"
    property string outgoingPage: ""
    property real pageProgress: 1
    property int slideDirection: 1
    readonly property bool navigating: pageSlide.running

    property string displayMode: "menu"
    property string selectedCereal: ""
    property string pendingTrigger: ""
    property string loadingFile: ""
    property string cutsceneFile: ""
    property string lastLoadingFile: ""
    property string lastCutsceneFile: ""
    property string errorText: ""
    property color controlBackdrop: "#eed9e8"
    readonly property bool menuEnabled: displayMode === "menu"
                                       && selectedCereal === ""
                                       && !navigating

    readonly property var cereals: [
        { key: "golden-rings", name: "Golden Rings", color: "#f9d15a",
          button: "PushButton_Round_Chartreuse.riv" },
        { key: "berry-crunch", name: "Berry Crunch", color: "#ff6db2",
          button: "PushButton_Square_HotPink.riv" },
        { key: "cocoa-crunch", name: "Cocoa Crunch", color: "#ba9cff",
          button: "PushButton_Round_Grape.riv" }
    ]

    readonly property var loadingFiles: [
        "Loading_Electric_Cobalt.riv",
        "Loading_Hot_Pink.riv",
        "Loading_Acid_Chartreuse.riv",
        "Loading_Electric_Violet.riv"
    ]

    readonly property var cutsceneFiles: [
        "Siamese_Ninja_Cut.riv", "Calico_Pirate_Cut.riv",
        "British_Shorthair_Mechanic_Cut.riv", "Maine_Coon_DJ_Cut.riv",
        "Sphynx_Scientist_Cut.riv", "Bengal_Courier_Cut.riv",
        "Abyssinian_Pilot_Cut.riv", "Persian_Magician_Cut.riv",
        "Corgi_Courier_Cut.riv", "Dachshund_Mechanic_Cut.riv",
        "Border_Collie_Reporter_Cut.riv", "Dalmatian_Firefighter_Cut.riv",
        "French_Bulldog_Gamer_Cut.riv", "Poodle_Magician_Cut.riv",
        "Beagle_Detective_Cut.riv", "Golden_Retriever_Lifeguard_Cut.riv"
    ]

    function assetPath(fileName) {
        if (!fileName)
            return ""
        if (typeof sceneDirectory !== "undefined" && sceneDirectory)
            return sceneDirectory + "/assets/" + fileName
        const resolved = String(Qt.resolvedUrl("assets/" + fileName))
        return decodeURIComponent(resolved.replace(/^file:\/\//, ""))
    }

    function randomDifferent(pool, previous) {
        const alternatives = pool.filter(file => file !== previous)
        return alternatives[Math.floor(Math.random() * alternatives.length)]
    }

    function goTo(nextPage) {
        if (!menuEnabled || page === nextPage)
            return
        errorText = ""
        outgoingPage = page
        slideDirection = nextPage === "home" ? -1 : 1
        pageProgress = 0
        page = nextPage
        pageSlide.start()
    }

    function positionFor(pageName) {
        if (pageName === page)
            return stage.width * slideDirection * (1 - pageProgress)
        return -stage.width * slideDirection * pageProgress
    }

    function selectCereal(choice) {
        if (!menuEnabled)
            return
        errorText = ""
        selectedCereal = choice.name
        scene.cerealRequested(choice.key)
        loadMakingScene()
    }

    function loadMakingScene() {
        lastLoadingFile = randomDifferent(loadingFiles, lastLoadingFile)
        pendingTrigger = "make"
        displayMode = "loading"
        loadingFile = lastLoadingFile
        assetTimeout.restart()
    }

    function loadCelebration() {
        lastCutsceneFile = randomDifferent(cutsceneFiles, lastCutsceneFile)
        pendingTrigger = "slidein"
        displayMode = "cutscene"
        loadingFile = ""
        cutsceneFile = lastCutsceneFile
        assetTimeout.restart()
    }

    function finishCycle() {
        assetTimeout.stop()
        debugTimer.stop()
        celebrationTimer.stop()
        page = "home"
        outgoingPage = ""
        pageProgress = 1
        loadingFile = ""
        cutsceneFile = ""
        selectedCereal = ""
        pendingTrigger = ""
        displayMode = "menu"
    }

    function reportFilmError(message, file) {
        errorText = message + " in " + file
        console.warn(errorText + " — " + assetPath(file))
        finishCycle()
    }

    NumberAnimation {
        id: pageSlide
        target: scene
        property: "pageProgress"
        from: 0
        to: 1
        duration: 310
        easing.type: Easing.OutCubic
        onFinished: scene.outgoingPage = ""
    }

    Timer {
        id: assetTimeout
        interval: 12000
        onTriggered: {
            const file = scene.displayMode === "loading" ? scene.loadingFile : scene.cutsceneFile
            scene.reportFilmError("Rive input “" + scene.pendingTrigger + "” did not become ready", file)
        }
    }

    Timer {
        id: debugTimer
        interval: scene.debugMakeMs
        onTriggered: scene.loadCelebration()
    }

    Timer {
        id: celebrationTimer
        interval: scene.cutsceneMs + scene.cutsceneHoldMs
        onTriggered: scene.finishCycle()
    }

    Item {
        id: stage
        width: 1280
        height: 720
        anchors.centerIn: parent
        scale: Math.min(scene.width / width, scene.height / height)
        clip: true

        Item {
            id: menus
            anchors.fill: parent
            visible: scene.displayMode === "menu"
            z: 1

            Page {
                pageName: "home"
                background: scene.paper

                Text {
                    x: 88
                    y: 71
                    text: "Cereal Station"
                    color: scene.ink
                    font.family: "Arial Black"
                    font.pixelSize: 67
                    font.bold: true
                }

                RiveControl {
                    x: 265; y: 235
                    width: 280; height: 243
                    label: "Make Cereal"
                    fileName: "PushButton_Round_Chartreuse.riv"
                    enabled: scene.menuEnabled && scene.page === "home"
                    onChosen: scene.goTo("cereal")
                }

                RiveControl {
                    x: 735; y: 235
                    width: 280; height: 243
                    label: "Control Panel"
                    fileName: "PushButton_Square_Grape.riv"
                    enabled: scene.menuEnabled && scene.page === "home"
                    onChosen: scene.goTo("controls")
                }

                Text {
                    x: 88; y: 602
                    width: 1100
                    text: scene.errorText
                    visible: text !== ""
                    color: "#9e1750"
                    font.pixelSize: 24
                    font.bold: true
                }
            }

            Page {
                id: cerealPage
                pageName: "cereal"
                background: "#efe5ff"

                property int selectedIndex: 0

                function rotateBy(amount) {
                    if (scene.menuEnabled && scene.page === "cereal")
                        selectedIndex = (selectedIndex + amount + 3) % 3
                }

                NavButton {
                    x: 64; y: 45
                    label: "‹  Home"
                    enabled: scene.menuEnabled && scene.page === "cereal"
                    onChosen: scene.goTo("home")
                }

                Text {
                    x: 65; y: 131
                    text: "Make Cereal"
                    color: scene.ink
                    font.family: "Arial Black"
                    font.pixelSize: 52
                    font.bold: true
                }

                CarouselCard { optionIndex: 0 }
                CarouselCard { optionIndex: 1 }
                CarouselCard { optionIndex: 2 }

                NavButton {
                    x: 475; y: 621
                    width: 78
                    label: "‹"
                    enabled: scene.menuEnabled && scene.page === "cereal"
                    onChosen: cerealPage.rotateBy(-1)
                }

                Text {
                    x: 552; y: 621
                    width: 176; height: 55
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: scene.ink
                    font.bold: true
                    font.pixelSize: 19
                    text: (cerealPage.selectedIndex + 1) + " / 3"
                }

                NavButton {
                    x: 728; y: 621
                    width: 78
                    label: "›"
                    enabled: scene.menuEnabled && scene.page === "cereal"
                    onChosen: cerealPage.rotateBy(1)
                }


            }

            Page {
                pageName: "controls"
                background: scene.controlBackdrop

                NavButton {
                    x: 64; y: 45
                    label: "‹  Home"
                    enabled: scene.menuEnabled && scene.page === "controls"
                    onChosen: scene.goTo("home")
                }

                Text {
                    x: 64; y: 130
                    text: "Control Panel"
                    color: scene.ink
                    font.family: "Arial Black"
                    font.pixelSize: 52
                    font.bold: true
                }

                Column {
                    x: 70; y: 215
                    spacing: 10
                    Text { text: "Pulse controls"; color: scene.ink; font.pixelSize: 19; font.bold: true }
                    Grid {
                        columns: 2
                        columnSpacing: 18
                        rowSpacing: 4
                        Accessory { label: "Whiz-Bang A"; controlId: "effect-a"; fileName: "PushButton_Round_Chartreuse.riv"; backdrop: "#e7f3ac"; latching: false }
                        Accessory { label: "Whiz-Bang B"; controlId: "effect-b"; fileName: "PushButton_Round_Grape.riv"; backdrop: "#d9c4ff"; latching: false }
                        Accessory { label: "Light Pulse A"; controlId: "light-pulse"; fileName: "PushButton_Round_Cobalt.riv"; backdrop: "#b3d5ff"; latching: false }
                        Accessory { label: "Light Pulse B"; controlId: "light-pulse-b"; fileName: "PushButton_Round_Tangerine.riv"; backdrop: "#ffd1aa"; latching: false }
                    }
                }

                Rectangle { x: 462; y: 212; width: 2; height: 414; color: "#3323182b" }

                Column {
                    x: 515; y: 215
                    spacing: 10
                    Text { text: "Test controls"; color: scene.ink; font.pixelSize: 19; font.bold: true }
                    Row {
                        spacing: 24
                        Accessory { label: "Mist Burst"; controlId: "mist-burst"; fileName: "PushButton_Square_Turquoise.riv"; backdrop: "#b2f0e2"; latching: false }
                        Accessory { label: "Effect Test"; controlId: "effect-test"; fileName: "PushButton_Square_HotPink.riv"; backdrop: "#ffbfdc"; latching: false }
                    }
                }

                Rectangle { x: 515; y: 417; width: 658; height: 2; color: "#3323182b" }

                Column {
                    x: 515; y: 443
                    spacing: 9
                    Text { text: "Latching switches"; color: scene.ink; font.pixelSize: 19; font.bold: true }
                    Row {
                        spacing: 18
                        Accessory { label: "Atomizer A"; controlId: "atomizer-a"; fileName: "Toggle_Turquoise.riv"; backdrop: "#aff0d8" }
                        Accessory { label: "Atomizer B"; controlId: "atomizer-b"; fileName: "Toggle_Grape.riv"; backdrop: "#e9ccff" }
                        Accessory { label: "Lights"; controlId: "lights-a"; fileName: "Toggle_Lemon.riv"; backdrop: "#ffefa9" }
                    }
                }
            }
        }

        Loader {
            anchors.fill: parent
            active: scene.loadingFile !== ""
            visible: scene.displayMode === "loading"
            z: 3
            sourceComponent: MakingScene {}
        }

        Loader {
            anchors.fill: parent
            active: scene.cutsceneFile !== ""
            visible: scene.displayMode === "cutscene"
            z: 4
            sourceComponent: CelebrationScene {}
        }
    }

    Behavior on controlBackdrop {
        ColorAnimation { duration: 170; easing.type: Easing.OutQuad }
    }

    component Page: Rectangle {
        id: pane
        required property string pageName
        required property color background

        width: stage.width
        height: stage.height
        x: scene.positionFor(pageName)
        color: background
        visible: scene.page === pageName || scene.outgoingPage === pageName
    }

    component NavButton: Rectangle {
        id: nav
        required property string label
        signal chosen()

        width: 150
        height: 55
        radius: 6
        color: scene.ink

        Text {
            anchors.centerIn: parent
            text: nav.label
            font.pixelSize: 22
            font.bold: true
            color: scene.paper
        }

        TapHandler {
            enabled: nav.enabled
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: nav.chosen()
        }
    }

    component FilePlayer: RiveQtQuickItem {
        id: player

        required property string fileName
        readonly property var inputNames: Array.from(
            liveInputs.riveInputs || [],
            input => typeof input === "string" ? input : input.text
        )
        signal assetFailed(string fileName)

        fileSource: scene.assetPath(fileName)
        interactive: false
        stateMachineInterface: RiveStateMachineInput { id: liveInputs }

        function chooseStateMachine() {
            if (loadingStatus === RiveQtQuickItem.Loaded
                    && stateMachines && stateMachines.length > 0
                    && currentStateMachineIndex !== 0)
                currentStateMachineIndex = 0
        }

        function fire(name) {
            if (!inputNames.includes(name))
                return false
            liveInputs.callTrigger(name)
            return true
        }

        Component.onCompleted: Qt.callLater(chooseStateMachine)
        onStateMachinesChanged: Qt.callLater(chooseStateMachine)
        onLoadingStatusChanged: {
            if (loadingStatus === RiveQtQuickItem.Error) {
                console.warn("Unable to load Rive asset " + fileSource)
                Qt.callLater(player.assetFailed, fileName)
            } else {
                Qt.callLater(chooseStateMachine)
            }
        }
    }

    component RiveControl: Item {
        id: control
        required property string label
        required property string fileName
        signal chosen()

        FilePlayer {
            id: controlArt
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            fileName: control.fileName

            readonly property bool toggleShape: fileName.startsWith("Toggle_")
            readonly property real artWidth: toggleShape ? 392 : 300
            readonly property real artHeight: toggleShape ? 280 : 200
            readonly property real artScale: Math.min((control.width - 10) / artWidth,
                                                     (control.height - 34) / artHeight)
            width: artWidth * artScale
            height: artHeight * artScale
            onAssetFailed: file => scene.errorText = "Could not load " + file
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: control.label
            color: scene.ink
            font.pixelSize: Math.max(16, Math.min(26, control.width / 10))
            font.bold: true
            elide: Text.ElideRight
        }

        TapHandler {
            enabled: control.enabled
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: {
                controlArt.fire("press")
                control.chosen()
            }
        }
    }

    component CarouselCard: Item {
        id: card
        required property int optionIndex

        readonly property var option: scene.cereals[optionIndex]
        readonly property int slot: (optionIndex - cerealPage.selectedIndex + 3) % 3
        readonly property bool featured: slot === 0

        x: featured ? 448 : (slot === 1 ? 855 : 122)
        y: featured ? 238 : 282
        width: featured ? 384 : 303
        height: featured ? 240 : 168
        z: featured ? 1 : 0
        enabled: scene.menuEnabled && scene.page === "cereal"

        Rectangle {
            anchors.fill: parent
            color: card.option.color
            border.width: card.featured ? 3 : 1
            border.color: scene.ink
            radius: 10
        }

        Text {
            anchors.centerIn: parent
            text: card.option.name
            color: scene.ink
            font.pixelSize: card.featured ? 38 : 26
            font.bold: true
        }

        TapHandler {
            enabled: card.enabled
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: scene.selectCereal(card.option)
        }

        Behavior on x { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
    }

    component Accessory: RiveControl {
        id: accessory
        required property string controlId
        required property color backdrop
        property bool latching: true
        property bool active: false
        property bool alternate: false

        objectName: controlId
        width: 172
        height: 156
        enabled: scene.menuEnabled && scene.page === "controls"

        onChosen: {
            if (latching) {
                active = !active
                scene.accessoryChanged(controlId, active)
                scene.controlBackdrop = active ? backdrop : Qt.lighter(backdrop, 1.18)
            } else {
                alternate = !alternate
                scene.accessoryPulseRequested(controlId)
                scene.controlBackdrop = alternate ? backdrop : Qt.lighter(backdrop, 1.18)
            }
        }
    }

    component Film: Item {
        id: film
        required property string fileName
        required property string trigger
        signal fired()
        property bool hasStarted: false

        function startWhenReady() {
            if (!visible || hasStarted || !filmPlayer.inputNames.includes(trigger))
                return
            firstFrame.restart()
        }

        Component.onCompleted: Qt.callLater(startWhenReady)
        onVisibleChanged: Qt.callLater(startWhenReady)

        Rectangle { anchors.fill: parent; color: scene.ink }

        FilePlayer {
            id: filmPlayer
            anchors.fill: parent
            fileName: film.fileName
            onInputNamesChanged: Qt.callLater(film.startWhenReady)
            onAssetFailed: file => scene.reportFilmError("Could not open Rive animation", file)
        }

        Timer {
            id: firstFrame
            interval: 35
            onTriggered: {
                if (!filmPlayer.fire(film.trigger))
                    return
                film.hasStarted = true
                film.fired()
            }
        }
    }

    component MakingScene: Film {
        fileName: scene.loadingFile
        trigger: "make"

        onFired: {
            assetTimeout.stop()
            scene.pendingTrigger = ""
            debugTimer.start()
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 47
            text: "Making " + scene.selectedCereal
            color: scene.ink
            font.pixelSize: 33
            font.bold: true
        }
    }

    component CelebrationScene: Film {
        fileName: scene.cutsceneFile
        trigger: "slidein"

        onFired: {
            assetTimeout.stop()
            scene.pendingTrigger = ""
            celebrationTimer.start()
        }
    }
}
