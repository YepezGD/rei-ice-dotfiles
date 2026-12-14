// REI ICE — panel de Plasma con el mismo lenguaje visual que la barra de Noctalia.
// Se ejecuta una sola vez desde ~/.local/share/rei-ice/apply-plasma.sh

function safe(fn) {
    try { fn(); } catch (e) { print("REI-ICE: " + e); }
}

// Quitar el panel por defecto de Plasma (instalación nueva).
var old = panels();
for (var i = 0; i < old.length; i++) {
    safe(function () { old[i].remove(); });
}

// Panel superior, fino y flotante.
var panel = new Panel();
panel.location = "top";
panel.height = 35;
safe(function () { panel.floating = true; });
safe(function () { panel.hiding = "none"; });
safe(function () { panel.alignment = "center"; });
safe(function () { panel.opacity = "translucent"; });

// Izquierda: lanzador + reloj (como la barra de Noctalia).
var kickoff = panel.addWidget("org.kde.plasma.kickoff");
safe(function () {
    kickoff.currentConfigGroup = ["General"];
    kickoff.writeConfig("icon", "start-here-kde");
});

var clock = panel.addWidget("org.kde.plasma.digitalclock");
safe(function () {
    clock.currentConfigGroup = ["Appearance"];
    clock.writeConfig("showDate", true);
    clock.writeConfig("dateFormat", "custom");
    clock.writeConfig("customDateFormat", "dddd dd/MM/yy");
    clock.writeConfig("use24hFormat", 2);
    clock.writeConfig("showSeconds", 0);
});

panel.addWidget("org.kde.plasma.panelspacer");

// Centro: escritorios virtuales.
var pager = panel.addWidget("org.kde.plasma.pager");
safe(function () {
    pager.currentConfigGroup = ["General"];
    pager.writeConfig("displayedText", "none");
    pager.writeConfig("showOnlyCurrentScreen", true);
});

// Centro: ventanas abiertas (barra de tareas compacta).
var tasks = panel.addWidget("org.kde.plasma.icontasks");
safe(function () {
    tasks.currentConfigGroup = ["General"];
    tasks.writeConfig("showOnlyCurrentDesktop", false);
    tasks.writeConfig("showOnlyCurrentScreen", true);
    tasks.writeConfig("showToolTips", true);
});

panel.addWidget("org.kde.plasma.panelspacer");

// Derecha: bandeja (red, volumen, notificaciones, batería...) + sesión.
var tray = panel.addWidget("org.kde.plasma.systemtray");
safe(function () {
    tray.currentConfigGroup = ["General"];
    tray.writeConfig("scaleIcons", true);
});

var session = panel.addWidget("org.kde.plasma.lock_logout");
safe(function () {
    session.currentConfigGroup = ["General"];
    session.writeConfig("show_lock", true);
    session.writeConfig("show_logout", true);
});

// Fondos: rei-ice para cada monitor (la imagen se recorta para llenar).
var ds = desktops();
for (var j = 0; j < ds.length; j++) {
    var d = ds[j];
    safe(function () {
        d.wallpaperPlugin = "org.kde.image";
        d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
        d.writeConfig("Image", "file://__PICTURES__/MAGI/rei-ice-1920x1080.png");
        d.writeConfig("FillMode", 2);
    });
}

print("REI-ICE: panel aplicado");
