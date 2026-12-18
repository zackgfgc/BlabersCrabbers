(function (window) {
    'use strict';

    var key = 'crabbersLeaderboard';
    var entries = [];
    var storageAvailable = true;
    var corrupt = false;

    function valid(name, milliseconds) {
        return typeof name === 'string' && name.trim().length > 0 && name.trim().length <= 50 &&
            typeof milliseconds === 'number' && isFinite(milliseconds) && milliseconds >= 0;
    }

    function sorted(items) {
        return items.sort(function (a, b) { return a.milliseconds - b.milliseconds; }).slice(0, 10);
    }

    function load() {
        if (!storageAvailable) return entries;
        var raw;
        try {
            raw = window.localStorage.getItem(key);
        } catch (e) {
            storageAvailable = false;
            return entries;
        }
        if (raw === null) {
            entries = [];
            corrupt = false;
            return entries;
        }
        try {
            var data = JSON.parse(raw);
            if (!Array.isArray(data) || !data.every(function (entry) {
                return entry && valid(entry.name, entry.milliseconds);
            })) throw new Error('Invalid leaderboard');
            entries = sorted(data.map(function (entry) {
                return { name: entry.name.trim(), milliseconds: entry.milliseconds };
            }));
            corrupt = false;
        } catch (e) {
            entries = [];
            corrupt = true;
        }
        return entries;
    }

    function add(name, milliseconds) {
        if (!valid(name, milliseconds)) return false;
        load();
        entries = sorted(entries.concat([{ name: name.trim(), milliseconds: milliseconds }]));
        if (storageAvailable) {
            try {
                window.localStorage.setItem(key, JSON.stringify(entries));
                corrupt = false;
            } catch (e) {
                storageAvailable = false;
            }
        }
        return true;
    }

    function reset() {
        if (storageAvailable) {
            try {
                window.localStorage.removeItem(key);
                entries = [];
                corrupt = false;
                return true;
            } catch (e) {
                storageAvailable = false;
            }
        }
        entries = [];
        corrupt = false;
        return false;
    }

    function render(container, status) {
        var items = load();
        while (container.firstChild) container.removeChild(container.firstChild);
        items.forEach(function (entry) {
            var row = container.ownerDocument.createElement('li');
            row.textContent = entry.name + ' - ' + (entry.milliseconds / 1000).toFixed(3) + ' s';
            container.appendChild(row);
        });
        if (status) {
            status.textContent = !storageAvailable ? 'Local storage is unavailable; scores are kept for this page only.' :
                corrupt ? 'Saved leaderboard data is invalid. Add a score to start again.' :
                items.length ? 'Fastest times saved in this browser.' : 'No scores yet. Play the game to set a time.';
        }
    }

    window.CrabbersLeaderboard = { add: add, render: render, reset: reset };
}(window));