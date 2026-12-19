window.seedData = {  };
window.seedElements = {  };
function formInput(element, context, event) {
    var fdata = new FormData(element.closest('form'));
    var obj = Object.fromEntries(fdata.entries());
    __PS_MV_REG = [];
    return fetchContact(element, context, obj, event);
};
function fieldIn(element, path, context, event) {
    __PS_MV_REG = [];
    return fetchContact(element, context, { path : path,
                                            data : element.value,
                                            branch : context.branch,
                                            system : context.system
                                          }, event);
};
function fetchContact(element, context, input, event) {
    var dataIn = new FormData();
    dataIn.append('path', (context.system + '*' + context.branch).toUpperCase());
    dataIn.append('input', new Blob([JSON.stringify(input)], { type : 'application/json' }));
    __PS_MV_REG = [];
    return fetch('/contact/', { method : 'POST', body : dataIn }).then(function (response) {
        return response.json();
    }).then(function (data) {
        return data;
    }).then('function' === typeof(event) ? event : ('undefined' !== typeof(event) ? function (data) {
        return htmx.trigger(element, event.next);
    } : null));
};
function seedContext(element) {
    var root = element.closest('[data-seed-branch]');
    return root ? { system : root.dataset.seedSystem, branch : root.dataset.seedBranch } : null;
};
function seedViewRoot(element) {
    var root = element.closest('[data-seed-branch]');
    if (root) {
        var selector = '[data-seed-system=\"' + root.dataset.seedSystem + '\"]' + '[data-seed-branch=\"' + root.dataset.seedBranch + '\"]';
        var outer = null;
        while (root.parentElement && (outer = root.parentElement.closest(selector))) {
            root = outer;
        };
    };
    return root;
};
if ('undefined' === typeof seedQueue) {
    var seedQueue = Promise.resolve();
};
function seedPost(element, context, envelope, handler) {
    return seedQueue = seedQueue.then(function () {
        __PS_MV_REG = [];
        return fetchContact(element, context, envelope, handler);
    })['catch'](function (error) {
        return console.error('Seed:', error);
    });
};
function seedFieldValue(element) {
    if (element.dataset.seedList) {
        return Array.from(element.querySelectorAll('[data-seed-item]')).map(function (item) {
            return item.dataset.seedItem;
        });
    } else {
        var data = element['_x_dataStack'] && Alpine.$data(element);
        return data && data.editor ? data.editor.value() : element.value;
    };
};
function seedGather(control, collection) {
    var root = seedViewRoot(control) || document;
    var fields = {  };
    var count = 0;
    root.querySelectorAll('[data-seed-in~=\"' + collection + '\"]').forEach(function (element) {
        fields[element.dataset.seedField] = seedFieldValue(element);
        __PS_MV_REG = [];
        return ++count;
    });
    __PS_MV_REG = [];
    return count > 0 ? fields : null;
};
if ('undefined' === typeof seedPending) {
    var seedPending = {  };
};
function seedPath(context) {
    return context.system + '*' + context.branch;
};
function seedTakeDrafts(context, except) {
    var pending = seedPending[seedPath(context)] || {  };
    var drafts = {  };
    Object.keys(pending).forEach(function (name) {
        return !(except && Object.prototype.hasOwnProperty.call(except, name)) ? (drafts[name] = pending[name]) : null;
    });
    seedPending[seedPath(context)] = {  };
    __PS_MV_REG = [];
    return drafts;
};
function seedRecord(element) {
    var collection = element && element.closest('[data-seed-record]');
    return collection ? collection.dataset.seedRecord : null;
};
function seedMakeEnvelope(context, action, args, target, collection, fields, record) {
    var envelope = { action : action || null,
                     args : args || {  },
                     target : target || null,
                     collection : collection || null,
                     fields : fields || {  },
                     drafts : seedTakeDrafts(context, fields),
                     record : record || null,
                     focus : null,
                     state : {  }
                   };
    var place = seedNavKeptPlace(seedPath(context));
    if (place) {
        envelope.focus = place.focus || null;
        envelope.visited = seedNavReportedVisited(place, context);
        envelope.modes = seedReportedModes(place.modes);
    };
    __PS_MV_REG = [];
    return envelope;
};
function seedReportedModes(modes) {
    return modes.filter(function (name) {
        var mode = seedMode(name);
        __PS_MV_REG = [];
        return !(mode && false === mode.reported);
    });
};
function seedEnvelope(control, context) {
    var args1 = control.dataset.args;
    var collection = control.dataset.seedSubmits;
    var fields = collection && seedGather(control, collection);
    __PS_MV_REG = [];
    return collection && !fields ? null : seedMakeEnvelope(context, control.dataset.action, args1 && JSON.parse(args1), control.dataset.target, collection, fields, seedRecord(control));
};
function seedRefreshRegions(regions) {
    return regions.length > 0 ? htmx.trigger(document.getElementById('main'), 'refresh') : null;
};
function seedRefresh(control, data) {
    var names = data && data.refresh;
    var regions = [];
    if (names) {
        names.forEach(function (name) {
            return document.querySelectorAll('[data-seed-region=\"' + name + '\"]').forEach(function (region) {
                return regions.push(region);
            });
        });
    };
    if (0 === regions.length) {
        regions.push(control.closest('[data-seed-region]') || document.getElementById('main'));
    };
    __PS_MV_REG = [];
    return seedRefreshRegions(regions);
};
function seedReloadView(system, branch) {
    var bodies = [];
    document.querySelectorAll('[data-seed-system=\"' + system + '\"][data-seed-region=\"' + branch + '\"]').forEach(function (region) {
        return region.querySelectorAll('[hx-post]').forEach(function (body) {
            return bodies.push(body);
        });
    });
    __PS_MV_REG = [];
    return bodies.length > 0 ? bodies.forEach(function (body) {
        return htmx.trigger(body, 'reload');
    }) : seedRefreshRegions([document.getElementById('main')]);
};
function seedRunOperation(control) {
    var name = control.dataset.seedOperation;
    var operation = seedNavOperations[name];
    var args = JSON.parse(control.dataset.seedArguments || '[]');
    var pane = seedPane(control);
    __PS_MV_REG = [];
    return operation ? operation({ pane : pane,
                                   place : pane && seedNavPlace(pane),
                                   point : control,
                                   target : control
                                 }, args) : console.error('Seed: no operation', name);
};
function seedActivate(control) {
    var context = seedContext(control);
    var envelope = context && seedEnvelope(control, context);
    if (!context) {
        __PS_MV_REG = [];
        return console.error('Seed: no branch context for control', control);
    } else if (!envelope) {
        __PS_MV_REG = [];
        return console.error('Seed: no fields to submit for', control.dataset.seedSubmits);
    } else {
        __PS_MV_REG = [];
        return seedPost(control, context, envelope, function (data) {
            __PS_MV_REG = [];
            return data && data.error ? console.error('Seed:', data.error) : seedRefresh(control, data);
        });
    };
};
function seedEditList(control) {
    var field = control.closest('[data-seed-field]');
    var context = field && seedContext(field);
    if (!context) {
        __PS_MV_REG = [];
        return console.error('Seed: no list field or branch context for', control);
    } else {
        var op = control.dataset.seedListOp;
        var envelope = seedMakeEnvelope(context, null, null, null, null, null, seedRecord(field));
        envelope.list = { field : field.dataset.seedField, op : op };
        if (op === 'extend') {
            var entry = field.querySelector('[data-seed-list-entry]');
            envelope.list.item = entry ? entry.value : '';
        } else {
            envelope.list.index = parseInt(control.dataset.seedListIndex, 10);
        };
        __PS_MV_REG = [];
        return seedPost(control, context, envelope, function (data) {
            __PS_MV_REG = [];
            return data && data.error ? console.error('Seed:', data.error) : seedRefresh(control, data);
        });
    };
};
function seedSendDraft(field) {
    var context = seedContext(field);
    if (context) {
        var pending = seedPending[seedPath(context)] || {  };
        pending[field.dataset.seedField] = seedFieldValue(field);
        seedPending[seedPath(context)] = pending;
        __PS_MV_REG = [];
        return seedPost(field, context, seedMakeEnvelope(context, null, null, null, null, null, seedRecord(field)), function (data) {
            return data && data.error ? console.error('Seed:', data.error) : null;
        });
    };
};
document.addEventListener('click', function (event) {
    if (event.target.closest) {
        var listOp = event.target.closest('[data-seed-list-op]');
        var operation = event.target.closest('[data-seed-operation]');
        var control = event.target.closest('[data-action]');
        if (listOp) {
            event.preventDefault();
            __PS_MV_REG = [];
            return seedEditList(listOp);
        } else if (operation) {
            event.preventDefault();
            __PS_MV_REG = [];
            return seedRunOperation(operation);
        } else if (control && !control.dataset.seedField) {
            event.preventDefault();
            __PS_MV_REG = [];
            return seedActivate(control);
        };
    };
});
document.addEventListener('change', function (event) {
    var field = event.target.closest && !event.target.matches('[data-seed-list-entry]') && event.target.closest('[data-seed-field]');
    __PS_MV_REG = [];
    return field ? seedSendDraft(field) : null;
});
if ('undefined' === typeof seedKeys) {
    var seedKeys = null;
};
function seedLoadKeys() {
    var main = document.getElementById('main');
    var text = main && main.dataset.seedKeys;
    return seedKeys = text ? JSON.parse(text) : null;
};
function seedMode(name) {
    return seedKeys && seedKeys.modes.find(function (mode) {
        return mode.name === name;
    });
};
function seedNavState() {
    var main = document.getElementById('main');
    var data = main && main['_x_dataStack'] && Alpine.$data(main);
    if (data && data.nav) {
        return data.nav;
    } else {
        if (!window.seedNav) {
            window.seedNav = { places : {  }, active : null };
        };
        return window.seedNav;
    };
};
function seedNavKeptPlace(path) {
    __PS_MV_REG = [];
    return seedNavState().places[path] || null;
};
function seedNavPlace(pane) {
    var path = seedPanePath(pane);
    if (!seedNavKeptPlace(path)) {
        seedNavState().places[path] = { focus : null,
                                     visited : {  },
                                     modes : []
                                   };
    };
    __PS_MV_REG = [];
    return seedNavKeptPlace(path);
};
function seedPane(element) {
    __PS_MV_REG = [];
    return element && element.closest ? seedViewRoot(element) : null;
};
function seedPanePath(pane) {
    __PS_MV_REG = [];
    return seedPath({ system : pane.dataset.seedSystem, branch : pane.dataset.seedBranch });
};
function seedNavGroupP(element) {
    return 'group' === element.dataset.nav;
};
function seedNavParent(element, pane) {
    var parent = element.parentElement && element.parentElement.closest('[data-nav]');
    return parent && pane.contains(parent) ? parent : null;
};
function seedNavRow(pane) {
    var marked = Array.from(pane.querySelectorAll('[data-nav]'));
    if (pane.matches('[data-nav]')) {
        marked.unshift(pane);
    };
    return marked.filter(function (element) {
        __PS_MV_REG = [];
        return !seedNavParent(element, pane);
    });
};
function seedNavChildren(group, pane) {
    return Array.from(group.querySelectorAll('[data-nav]')).filter(function (element) {
        __PS_MV_REG = [];
        return group === seedNavParent(element, pane);
    });
};
function seedNavEscapeKey(key) {
    __PS_MV_REG = [];
    return key.replace(new RegExp('%', 'g'), '%25').replace(new RegExp('/', 'g'), '%2F');
};
function seedNavUnescapeKey(key) {
    __PS_MV_REG = [];
    return key.replace(new RegExp('%2F', 'gi'), '/').replace(new RegExp('%25', 'g'), '%');
};
function seedNavPath(element, pane) {
    var keys = [];
    var node = element;
    var parent = null;
    while (parent = seedNavParent(node, pane)) {
        keys.unshift(seedNavEscapeKey(node.dataset.navKey));
        node = parent;
    };
    keys.unshift('@' + seedNavRow(pane).indexOf(node));
    __PS_MV_REG = [];
    return keys.join('/');
};
function seedNavResolve(path, pane) {
    var keys = (path || '').split('/');
    var head = keys[0];
    var node = '@' === head.charAt(0) && seedNavRow(pane)[parseInt(head.slice(1), 10)];
    var exact = node ? true : false;
    if (node) {
        var _js2 = keys.length;
        for (var i = 1; i < _js2; i += 1) {
            if (exact) {
                var child3 = seedNavChildren(node, pane).find(function (child) {
                    __PS_MV_REG = [];
                    return child.dataset.navKey === seedNavUnescapeKey(keys[i]);
                });
                if (child3) {
                    node = child3;
                } else {
                    exact = false;
                };
            };
        };
    };
    __PS_MV_REG = [];
    return { node : node || null, exact : exact };
};
function seedNavVisitedChild(group, pane, place) {
    var children = seedNavChildren(group, pane);
    var key = place.visited[seedNavPath(group, pane)];
    __PS_MV_REG = [];
    return key && children.find(function (child) {
        return child.dataset.navKey === key;
    }) || children[0] || null;
};
function seedNavDescend(node, pane, place, depth) {
    var child = null;
    var level = 0;
    while (seedNavGroupP(node) && ('undefined' === typeof(depth) || level < depth) && (child = seedNavVisitedChild(node, pane, place))) {
        node = child;
        ++level;
    };
    __PS_MV_REG = [];
    return node;
};
function seedNavSideways(node, pane, place, step) {
    var current = node;
    var parent = null;
    var depth = 0;
    var found = null;
    while (!found && (parent = seedNavParent(current, pane))) {
        var siblings = seedNavChildren(parent, pane);
        var index = step + siblings.indexOf(current);
        ++depth;
        if (index >= 0 && index < siblings.length) {
            found = seedNavDescend(siblings[index], pane, place, depth - 1);
        } else {
            current = parent;
        };
    };
    __PS_MV_REG = [];
    return found;
};
function seedNavStep(node, pane, place, direction) {
    if (direction === 'up') {
        __PS_MV_REG = [];
        return seedNavParent(node, pane);
    } else if (direction === 'down') {
        __PS_MV_REG = [];
        return seedNavGroupP(node) && seedNavVisitedChild(node, pane, place);
    } else {
        __PS_MV_REG = [];
        return seedNavSideways(node, pane, place, direction === 'right' ? 1 : -1);
    };
};
function seedNavRecord(pane, place, node) {
    place.focus = seedNavPath(node, pane);
    var parent = null;
    while (parent = seedNavParent(node, pane)) {
        place.visited[seedNavPath(parent, pane)] = node.dataset.navKey;
        node = parent;
    };
};
if ('undefined' === typeof seedNavQuiet) {
    var seedNavQuiet = false;
};
function seedNavFocus(element, quiet) {
    seedNavQuiet = quiet;
    element.focus();
    return seedNavQuiet = false;
};
function seedNavControlP(stop) {
    return stop.matches('button, a, [data-action], [data-seed-list-op]');
};
function seedNavFieldInput(stop) {
    __PS_MV_REG = [];
    return seedNavControlP(stop) ? null : stop.querySelector('input:not([type=hidden]), select, textarea');
};
function seedNavWidget(stop) {
    var data = stop['_x_dataStack'] && Alpine.$data(stop);
    return data && data.editor && data.editor.focus ? data.editor : null;
};
function seedNavEdit(stop, quiet) {
    var input = seedNavFieldInput(stop);
    var widget = seedNavWidget(stop);
    if (widget) {
        seedNavQuiet = quiet;
        var focused = widget.focus();
        seedNavQuiet = false;
        __PS_MV_REG = [];
        return focused;
    } else if (input) {
        seedNavFocus(input, quiet);
        __PS_MV_REG = [];
        return true;
    } else {
        __PS_MV_REG = [];
        return false;
    };
};
function seedNavEditingP(element) {
    return element && element.matches && (element.matches('input, select, textarea') || element.closest('.cm-editor') || element.isContentEditable) ? true : false;
};
if ('undefined' === typeof seedNavStandIns) {
    var seedNavStandIns = {  };
};
if ('undefined' === typeof seedCarrying) {
    var seedCarrying = {  };
};
if ('undefined' === typeof seedSortPending) {
    var seedSortPending = {  };
};
if ('undefined' === typeof seedWidgetModes) {
    var seedWidgetModes = {  };
};
function seedNavEnterWidgetMode(context) {
    var point3 = context.point;
    var data = point3['_x_dataStack'] && Alpine.$data(point3);
    var mode = data && data.keymode;
    if (mode && seedMode(mode)) {
        var modes4 = context.place.modes;
        if (!modes4.includes(mode)) {
            modes4.push(mode);
        };
        seedWidgetModes[seedPanePath(context.pane)] = { mode : mode, stop : point3 };
        if (data.enterMode) {
            data.enterMode();
        };
        seedNavMark(context.pane);
        __PS_MV_REG = [];
        return true;
    } else {
        __PS_MV_REG = [];
        return false;
    };
};
function seedNavLeaveWidgetMode(path) {
    var widget = seedWidgetModes[path];
    var place = seedNavKeptPlace(path);
    if (widget) {
        delete seedWidgetModes[path];
        __PS_MV_REG = [];
        return place ? (place.modes = place.modes.filter(function (mode) {
            return mode !== widget.mode;
        })) : null;
    };
};
if ('undefined' === typeof seedSortBindings) {
    var seedSortBindings = [];
};
function seedNavFollow(target) {
    var state = seedNavState();
    var pane = seedPane(target);
    var node = pane && target.closest('[data-nav]');
    if (node && pane.contains(node)) {
        var place = seedNavPlace(pane);
        var path = seedPanePath(pane);
        var carry = seedCarrying[path];
        if (carry && node !== carry.item) {
            seedSortEnd(pane, 'Put back.');
        };
        var widget = seedWidgetModes[path];
        if (widget && node !== widget.stop) {
            seedNavLeaveWidgetMode(path);
        };
        seedNavRecord(pane, place, node);
        place.modes = place.modes.filter(function (mode) {
            return mode !== 'field-editing';
        });
        if ('stop' === node.dataset.nav && seedNavEditingP(target)) {
            place.modes.push('field-editing');
        };
        delete seedNavStandIns[path];
        state.active = path;
        __PS_MV_REG = [];
        return seedNavMark(pane);
    } else {
        var place5 = state.active && seedNavKeptPlace(state.active);
        var carry6 = state.active && seedCarrying[state.active];
        if (carry6) {
            seedSortEnd(carry6.pane, 'Put back.');
        };
        if (state.active) {
            seedNavLeaveWidgetMode(state.active);
        };
        __PS_MV_REG = [];
        return place5 && place5.modes.includes('field-editing') ? (place5.modes = place5.modes.filter(function (mode) {
            return mode !== 'field-editing';
        })) : null;
    };
};
function seedNavMark(pane) {
    var state = seedNavState();
    var path = seedPanePath(pane);
    var place = seedNavKeptPlace(path);
    var resolved = place && place.focus && seedNavResolve(place.focus, pane);
    var point = resolved && resolved.exact && resolved.node;
    pane.querySelectorAll('.seed-point, .seed-point-group').forEach(function (element) {
        return element.classList.remove('seed-point', 'seed-point-group');
    });
    pane.querySelectorAll('[data-nav], [data-nav=stop] input, [data-nav=stop] select,' + ' [data-nav=stop] textarea, [data-nav=stop] .cm-content').forEach(function (element) {
        return element.setAttribute('tabindex', '-1');
    });
    if (pane.matches('[data-nav]')) {
        pane.setAttribute('tabindex', '-1');
    };
    seedNavRow(pane).forEach(function (member) {
        __PS_MV_REG = [];
        return (point && member.contains(point) ? point : seedNavDescend(member, pane, place || { visited : {  } })).setAttribute('tabindex', '0');
    });
    if (point && path === state.active) {
        point.classList.add('seed-point');
        var group = seedNavParent(point, pane);
        __PS_MV_REG = [];
        return group ? group.classList.add('seed-point-group') : null;
    };
};
function seedNavRestore(pane) {
    var path = seedPanePath(pane);
    var place = seedNavPlace(pane);
    var resolved = seedNavResolve(place.focus || '@0', pane);
    var node7 = resolved.node;
    var editing = place.modes.includes('field-editing');
    seedNavState().active = path;
    if (node7) {
        if (!resolved.exact) {
            var standIn = seedNavDescend(seedNavRow(pane).find(function (member) {
                return member.contains(node7);
            }), pane, { visited : {  } });
            seedNavFocus(standIn, true);
            seedNavStandIns[path] = standIn;
        } else if (editing && 'stop' === node7.dataset.nav && seedNavEdit(node7, false)) {
            delete seedNavStandIns[path];
        } else if (editing && 'stop' === node7.dataset.nav && !seedNavControlP(node7) && !seedNavFieldInput(node7)) {
            seedNavFocus(node7, true);
            seedNavStandIns[path] = node7;
        } else {
            delete seedNavStandIns[path];
            seedNavFocus(node7, false);
        };
    };
    __PS_MV_REG = [];
    return seedNavMark(pane);
};
function seedNavFocusLostP() {
    var active = document.activeElement;
    return !active || active === document.body || !document.body.contains(active);
};
function seedNavSettle() {
    Object.keys(seedCarrying).forEach(function (path) {
        __PS_MV_REG = [];
        return seedSortEnd(seedCarrying[path].pane, 'The list was refreshed; the item was put back.');
    });
    seedSortPending = {  };
    var state = seedNavState();
    var panes = [];
    document.querySelectorAll('[data-nav]').forEach(function (element) {
        var pane = seedPane(element);
        __PS_MV_REG = [];
        return pane && !panes.includes(pane) ? panes.push(pane) : null;
    });
    panes.forEach(function (pane) {
        var path = seedPanePath(pane);
        var carrier = pane.matches('[data-seed-place]') ? pane : pane.querySelector('[data-seed-place]');
        if (carrier && !seedNavKeptPlace(path)) {
            var carried = JSON.parse(carrier.dataset.seedPlace);
            state.places[path] = { focus : carried.focus || null,
                                visited : carried.visited || {  },
                                modes : carried.modes || []
                              };
            if (!state.active) {
                state.active = path;
            };
        };
        seedNavMark(pane);
        __PS_MV_REG = [];
        return path === state.active && (seedNavFocusLostP() || document.activeElement === seedNavStandIns[path]) ? seedNavRestore(pane) : null;
    });
    seedSortBindAll();
    __PS_MV_REG = [];
    return null;
};
function seedNavWidgetReady(element) {
    var pane = seedPane(element);
    if (pane) {
        seedNavMark(pane);
        __PS_MV_REG = [];
        return element === seedNavStandIns[seedPanePath(pane)] && element === document.activeElement ? seedNavRestore(pane) : null;
    };
};
function seedNavReportedVisited(place, context) {
    var element = document.querySelector('[data-seed-system=\"' + context.system + '\"]' + '[data-seed-branch=\"' + context.branch + '\"]');
    var pane = element && seedViewRoot(element);
    var visited = {  };
    Object.keys(place.visited).forEach(function (path) {
        __PS_MV_REG = [];
        return !pane || seedNavResolve(path, pane).exact ? (visited[path] = place.visited[path]) : null;
    });
    __PS_MV_REG = [];
    return visited;
};
function seedAnnounce(text) {
    var region = document.getElementById('seed-announce');
    if (!region) {
        region = document.createElement('div');
        region.setAttribute('id', 'seed-announce');
        region.setAttribute('role', 'status');
        region.setAttribute('aria-live', 'polite');
        region.classList.add('is-sr-only');
        document.body.appendChild(region);
    };
    return region.textContent = region.textContent === text ? text + String.fromCharCode(160) : text;
};
if ('undefined' === typeof seedNavOperations) {
    var seedNavOperations = {  };
};
seedNavOperations['move'] = function (context, args) {
    var target = seedNavStep(context.point, context.pane, context.place, args[0]);
    if (target) {
        seedNavFocus(target, false);
    };
    __PS_MV_REG = [];
    return true;
};
seedNavOperations['bank'] = function (context, args) {
    var pane8 = context.pane;
    var row = seedNavRow(pane8);
    var count = row.length;
    var index = row.findIndex(function (member) {
        return member.contains(context.point);
    });
    if (count > 1) {
        seedNavFocus(seedNavDescend(row[((index + count + (args[0] === 'next' ? 1 : -1)) % count + count) % count], pane8, context.place), false);
    };
    __PS_MV_REG = [];
    return true;
};
seedNavOperations['engage'] = function (context) {
    var point9 = context.point;
    if (seedNavGroupP(point9)) {
        var child = seedNavVisitedChild(point9, context.pane, context.place);
        if (child) {
            seedNavFocus(child, false);
        };
        __PS_MV_REG = [];
        return true;
    } else if (seedNavControlP(point9)) {
        point9.click();
        __PS_MV_REG = [];
        return true;
    } else if (seedNavEnterWidgetMode(context)) {
        __PS_MV_REG = [];
        return true;
    } else {
        __PS_MV_REG = [];
        return seedNavEdit(point9, false);
    };
};
seedNavOperations['alternate'] = function (context) {
    var sequence = seedSortItem(context.point, context.pane);
    if (sequence) {
        __PS_MV_REG = [];
        return seedSortPickUp(context, sequence);
    } else {
        seedAnnounce('Nothing else is available here yet.');
        __PS_MV_REG = [];
        return true;
    };
};
seedNavOperations['cancel'] = function () {
    return false;
};
seedNavOperations['field-editing:submit'] = function (context) {
    var target10 = context.target;
    if (target10.matches('input[data-seed-submits]')) {
        seedActivate(target10);
        __PS_MV_REG = [];
        return true;
    } else if (target10.matches('[data-seed-list-entry]')) {
        var add = target10.closest('[data-seed-field]').querySelector('[data-seed-list-op=\"extend\"]');
        if (add) {
            seedEditList(add);
        };
        __PS_MV_REG = [];
        return true;
    } else {
        __PS_MV_REG = [];
        return false;
    };
};
seedNavOperations['field-editing:cancel'] = function (context) {
    seedNavFocus(context.point, false);
    __PS_MV_REG = [];
    return true;
};
if ('undefined' === typeof seedMenuPressed) {
    var seedMenuPressed = false;
};
function seedNavUniversal(term, context) {
    var name = term[term.length - 1];
    if (name === 'exit-mode' && 1 === term.length) {
        if (context.place.modes.length > 0) {
            seedSortEnd(context.pane, 'Put back.');
            delete seedWidgetModes[seedPanePath(context.pane)];
            context.place.modes = [];
            seedNavFocus(context.point, false);
            __PS_MV_REG = [];
            return true;
        } else {
            __PS_MV_REG = [];
            return false;
        };
    } else if (name === 'menu') {
        seedAnnounce('No menu is available yet.');
        seedMenuPressed = true;
        setTimeout(function () {
            return seedMenuPressed = false;
        }, 1000);
        __PS_MV_REG = [];
        return true;
    } else {
        __PS_MV_REG = [];
        return false;
    };
};
function seedNavCell(mode, term) {
    var name = term[term.length - 1];
    var slots = term.slice(0, -1).sort().join(' ');
    return mode.cells.find(function (cell) {
        return cell.term === name && slots === cell.slots.slice().sort().join(' ');
    });
};
function seedNavPress(term, target) {
    var pane = seedPane(target);
    var node = pane && target.closest('[data-nav]');
    if (!(seedKeys && node && pane.contains(node))) {
        __PS_MV_REG = [];
        return false;
    } else {
        seedNavFollow(target);
        var place = seedNavPlace(pane);
        var stack = [seedMode('form-tree')];
        var context = { pane : pane,
                        place : place,
                        point : node,
                        target : target
                      };
        var result = null;
        var done = false;
        var index = 0;
        place.modes.forEach(function (name) {
            __PS_MV_REG = [];
            return seedMode(name) ? stack.push(seedMode(name)) : null;
        });
        index = stack.length - 1;
        while (!done && index >= 0) {
            var mode = stack[index];
            var cell = seedNavCell(mode, term);
            var operation11 = cell && (seedNavOperations[mode.name + ':' + cell.operation] || seedNavOperations[cell.operation]);
            if (cell) {
                result = operation11 && operation11(context, cell.arguments) ? true : false;
                done = true;
            } else if (mode.opaque) {
                result = !seedNavEditingP(target);
                done = true;
            };
            --index;
        };
        __PS_MV_REG = [];
        return done ? result : seedNavUniversal(term, context);
    };
};
function seedNavBind() {
    if (seedKeys && window.Mousetrap) {
        return seedKeys.combos.forEach(function (combo) {
            return Mousetrap.bind(combo.combo, function (event) {
                __PS_MV_REG = [];
                return !event.defaultPrevented && seedNavPress(combo.term, event.target) ? false : true;
            }, 'keydown');
        });
    };
};
if ('undefined' === typeof seedKeyNames) {
    var seedKeyNames = { 'ArrowLeft' : 'left',
                         'ArrowRight' : 'right',
                         'ArrowUp' : 'up',
                         'ArrowDown' : 'down',
                         'Enter' : 'enter',
                         'Escape' : 'esc',
                         'Tab' : 'tab',
                         ' ' : 'space',
                         'Backspace' : 'backspace',
                         'Delete' : 'del',
                         'Insert' : 'ins',
                         'Home' : 'home',
                         'End' : 'end',
                         'PageUp' : 'pageup',
                         'PageDown' : 'pagedown',
                         '+' : 'plus'
                       };
};
function seedNavTerm(event) {
    var key11 = event.key || '';
    var name = seedKeyNames[key11] || 1 === key11.length && key11.toLowerCase() || (new RegExp('^F[0-9]+$')).test(key11) && key11.toLowerCase();
    var modifiers = [];
    if (event.shiftKey) {
        modifiers.push('shift');
    };
    if (event.ctrlKey) {
        modifiers.push('ctrl');
    };
    if (event.altKey) {
        modifiers.push('alt');
    };
    if (event.metaKey) {
        modifiers.push('meta');
    };
    var combo = modifiers.concat([name]).join('+');
    var found = name && seedKeys && seedKeys.combos.find(function (entry) {
        return entry.combo === combo;
    });
    __PS_MV_REG = [];
    return found ? found.term : null;
};
document.addEventListener('keydown', function (event) {
    var target12 = event.target;
    if (!event.defaultPrevented && target12.matches && target12.matches('input, select, textarea')) {
        var term = seedNavTerm(event);
        __PS_MV_REG = [];
        return term && seedNavPress(term, target12) ? event.preventDefault() : null;
    };
});
document.addEventListener('keydown', function (event) {
    __PS_MV_REG = [];
    return 'ContextMenu' === event.key && !event.defaultPrevented && seedNavPress(['menu'], event.target) ? event.preventDefault() : null;
});
document.addEventListener('contextmenu', function (event) {
    if (seedMenuPressed) {
        seedMenuPressed = false;
        return event.preventDefault();
    };
});
if ('undefined' === typeof seedEditorKeyNames) {
    var seedEditorKeyNames = { 'esc' : 'Escape',
                               'enter' : 'Enter',
                               'tab' : 'Tab',
                               'space' : 'Space',
                               'left' : 'ArrowLeft',
                               'right' : 'ArrowRight',
                               'up' : 'ArrowUp',
                               'down' : 'ArrowDown',
                               'backspace' : 'Backspace',
                               'del' : 'Delete',
                               'ins' : 'Insert',
                               'home' : 'Home',
                               'end' : 'End',
                               'pageup' : 'PageUp',
                               'pagedown' : 'PageDown',
                               'plus' : '+'
                             };
};
if ('undefined' === typeof seedEditorModifiers) {
    var seedEditorModifiers = { 'shift' : 'Shift',
                                'ctrl' : 'Ctrl',
                                'alt' : 'Alt',
                                'meta' : 'Meta',
                                'mod' : 'Mod'
                              };
};
function seedEditorKeys(element) {
    var mode = seedMode('field-editing');
    var keys = [];
    if (mode) {
        seedKeys.combos.forEach(function (combo) {
            if (seedNavCell(mode, combo.term)) {
                var parts = combo.combo.split('+');
                __PS_MV_REG = [];
                return keys.push({ key : parts.map(function (part, index) {
                    return index < parts.length - 1 ? seedEditorModifiers[part] : seedEditorKeyNames[part] || part;
                }).join('-'), run : function () {
                    __PS_MV_REG = [];
                    return seedNavPress(combo.term, document.activeElement || element);
                } });
            };
        });
    };
    __PS_MV_REG = [];
    return keys;
};
document.addEventListener('focusin', function (event) {
    __PS_MV_REG = [];
    return !seedNavQuiet ? seedNavFollow(event.target) : null;
});
document.addEventListener('htmx:afterSettle', function () {
    __PS_MV_REG = [];
    return seedNavSettle();
});
seedLoadKeys();
seedNavBind();
seedNavSettle();
function seedParams(element) {
    var text = element.dataset.seedParams;
    return text ? JSON.parse(text) : {  };
};
if ('undefined' === typeof seedDraftDelay) {
    var seedDraftDelay = 800;
};
Alpine.data('seedEditor', function () {
    var view = null;
    var initial = '';
    var timer = null;
    return { editor : { value : function () {
        return view ? view.state.doc.toString() : initial;
    }, focus : function () {
        if (view) {
            view.focus();
            return true;
        } else {
            return false;
        };
    } }, init : function () {
        var element = this.$el;
        var params = seedParams(element);
        var start = function (text) {
            initial = text || '';
            view = createCodemirror(element, initial, params.language, { keys : seedEditorKeys(element) });
            seedNavWidgetReady(element);
            __PS_MV_REG = [];
            return element.dataset.seedField ? element.addEventListener('keyup', function () {
                clearTimeout(timer);
                __PS_MV_REG = [];
                return timer = setTimeout(function () {
                    __PS_MV_REG = [];
                    return seedSendDraft(element);
                }, seedDraftDelay);
            }) : null;
        };
        __PS_MV_REG = [];
        return params.branch ? fetchContact(element, params, { text : [0] }, function (data) {
            __PS_MV_REG = [];
            return start(data.text);
        }) : start(element.dataset.content);
    } };
});
function realize(system, branch, element) {
    return function (input) {
        __PS_MV_REG = [];
        return fetch('/contact/', { method : 'POST',
                                    headers : { 'Content-type' : 'application/json; charset=UTF-8' },
                                    body : JSON.stringify({ system : system,
                                                            branch : branch,
                                                            input : input
                                                          })
                                  }).then(function (response) {
            return response.json();
        }).then(function (data) {
            return htmx.trigger(element, 'refresh');
        });
    };
};
function registerExclusiveToggleArray(data, actions, state) {
    return function (key, index) {
        if (key) {
            console.log('xx', data, state, actions[key], actions);
            actions[key](data);
            return state.index = index;
        };
    };
};
function initializeDraggable(element, mode, inSeries) {
    var handleContainer = null;
    var handle = null;
    Array.from(element.childNodes).filter(function (item) {
        return (item instanceof HTMLElement);
    }).map(function (n, itemIndex) {
        if ('FORM' === n.tagName) {
            return Array.from(n.childNodes).filter(function (item) {
                return (item instanceof HTMLElement);
            }).map(function (n, itemIndex) {
                return n.className === 'field has-addons' ? (handleContainer = n) : null;
            });
        } else {
            return n.className === 'field has-addons' ? (handleContainer = n) : null;
        };
    });
    if (handleContainer) {
        var _js13 = handleContainer.childNodes;
        var _js15 = _js13.length;
        for (var _js14 = 0; _js14 < _js15; _js14 += 1) {
            var n = _js13[_js14];
            if (n.className === 'control drag-handle') {
                handle = n;
                break;
            };
        };
    };
    if ('undefined' !== typeof(inSeries)) {
        var drops = { element : element,
                      dragHandle : handle,
                      onDragStart : mcodeHandlerOnDrag(inSeries, mode)
                    };
        draggable(drops);
        __PS_MV_REG = [];
        return null;
    };
};
function mcodeDropTarget(element, mode, dragging, n) {
    return { element : n,
             getData : function (data) {
        __PS_MV_REG = [];
        return attachClosestEdge({  }, { element : n,
                                         input : data.input,
                                         allowedEdges : ['top', 'bottom']
                                       });
    },
             onDragEnter : function (event) {
        if (!event.self.element.isEqualNode(event.source.element)) {
            var closestEdge = extractClosestEdge(event.self.data);
            if (!closestEdge) {
                __PS_MV_REG = [];
                return null;
            } else {
                var indicator = getDropIndicator(closestEdge, '8px');
                __PS_MV_REG = [];
                return n.insertAdjacentElement('afterend', indicator);
            };
        };
    },
             onDragLeave : function (event) {
        if (!event.self.element.isEqualNode(event.source.element)) {
            return n.nextElementSibling ? n.nextElementSibling.remove() : null;
        };
    },
             onDrop : function (event) {
        var closestEdge = extractClosestEdge(event.self.data);
        if (n.nextElementSibling) {
            n.nextElementSibling.remove();
        };
        __PS_MV_REG = [];
        return fetchContact(element, mode, { path : element.getAttribute('meta-path'), sort : [parseInt(dragging.source.element.getAttribute('index')), parseInt(n.getAttribute('index')) + (function () {
            switch (closestEdge) {
            case 'bottom':
                return 0;
            case 'top':
                return 0;
            };
        })()] }, function () {
            return htmx.trigger(element, 'reload');
        });
    }
           };
};
function mcodeHandlerOnDrag(element, mode) {
    return function (dragging) {
        return Array.from(element.childNodes).filter(function (item) {
            return (item instanceof HTMLElement);
        }).map(function (n, itemIndex) {
            __PS_MV_REG = [];
            return 3 !== n.nodeType && null === n.getAttribute('data-drop-target-for-element') ? dropTargetForElements(mcodeDropTarget(element, mode, dragging, n)) : null;
        });
    };
};
function seedSortItems(sequence, pane) {
    return Array.from(sequence.querySelectorAll('[data-nav]')).filter(function (element) {
        var parent = seedNavParent(element, pane);
        __PS_MV_REG = [];
        return !(parent && parent !== sequence && sequence.contains(parent));
    });
};
function seedSortItem(node, pane) {
    var sequence = node && node.parentElement && node.parentElement.closest('[data-seed-sort]');
    __PS_MV_REG = [];
    return sequence && seedSortItems(sequence, pane).includes(node) ? sequence : null;
};
function seedSortKey(item) {
    __PS_MV_REG = [];
    return 'undefined' === typeof(item.dataset.seedItem) ? item.dataset.navKey : item.dataset.seedItem;
};
function seedSortLabel(item) {
    if ('undefined' === typeof(item.dataset.seedItem)) {
        var copy = item.cloneNode(true);
        copy.querySelectorAll('.mfn-drag-handle, .is-sr-only').forEach(function (element) {
            return element.remove();
        });
        __PS_MV_REG = [];
        return copy.textContent.replace(new RegExp('\\s+', 'g'), ' ').trim();
    } else {
        __PS_MV_REG = [];
        return item.dataset.seedItem;
    };
};
function seedSortGaps(carry) {
    var gaps = [];
    var _js16 = carry.count;
    for (var gap = 0; gap <= _js16; gap += 1) {
        if (gap !== 1 + carry.origin) {
            gaps.push(gap);
        };
    };
    return gaps;
};
function seedSortUnmark(sequence) {
    return sequence.querySelectorAll('.seed-carried, .seed-drop-before, .seed-drop-after').forEach(function (element) {
        return element.classList.remove('seed-carried', 'seed-drop-before', 'seed-drop-after');
    });
};
function seedSortMark(carry) {
    var items = seedSortItems(carry.sequence, carry.pane);
    seedSortUnmark(carry.sequence);
    carry.item.classList.add('seed-carried');
    __PS_MV_REG = [];
    return carry.gap < items.length ? items[carry.gap].classList.add('seed-drop-before') : items[items.length - 1].classList.add('seed-drop-after');
};
function seedSortWhere(carry) {
    var items = seedSortItems(carry.sequence, carry.pane);
    if (carry.gap === carry.origin) {
        __PS_MV_REG = [];
        return 'In its place.';
    } else if (carry.gap >= items.length) {
        __PS_MV_REG = [];
        return 'At the end.';
    } else {
        __PS_MV_REG = [];
        return 'Before ' + seedSortLabel(items[carry.gap]) + '.';
    };
};
function seedSortPickUp(context, sequence) {
    var pane17 = context.pane;
    var path = seedPanePath(pane17);
    var item = context.point;
    var items = seedSortItems(sequence, pane17);
    var origin = items.indexOf(item);
    if (seedSortPending[path]) {
        seedAnnounce('The last move is not finished yet.');
    } else {
        var carry = { pane : pane17,
                      sequence : sequence,
                      item : item,
                      origin : origin,
                      gap : origin,
                      count : items.length
                    };
        seedCarrying[path] = carry;
        context.place.modes.push('carrying');
        seedSortMark(carry);
        seedAnnounce('Picked up ' + seedSortLabel(item) + ', ' + (origin + 1) + ' of ' + items.length + '.');
    };
    __PS_MV_REG = [];
    return true;
};
function seedSortEnd(pane, message) {
    var path = seedPanePath(pane);
    var carry = seedCarrying[path];
    var place = seedNavKeptPlace(path);
    if (carry) {
        delete seedCarrying[path];
        seedSortUnmark(carry.sequence);
        if (place) {
            place.modes = place.modes.filter(function (mode) {
                return mode !== 'carrying';
            });
        };
        if (message) {
            seedAnnounce(message);
        };
    };
    __PS_MV_REG = [];
    return carry;
};
function seedSortSend(pane, sequence, item, before) {
    var context = seedContext(item);
    var path = seedPanePath(pane);
    var field = 'undefined' !== typeof(item.dataset.seedItem) && sequence.closest('[data-seed-field]');
    var envelope = field ? seedMakeEnvelope(context, null, null, null, null, null, seedRecord(field)) : seedMakeEnvelope(context, 'reposition', { sequence : sequence.dataset.seedSort,
                                                                                                                                                  item : item.dataset.navKey,
                                                                                                                                                  before : before
                                                                                                                                                }, null, null, null);
    if (field) {
        envelope.list = { field : field.dataset.seedField,
                       op : 'reposition',
                       item : item.dataset.seedItem,
                       before : before
                     };
    };
    seedSortPending[path] = true;
    __PS_MV_REG = [];
    return seedPost(item, context, envelope, function (data) {
        if (data && data.error) {
            delete seedSortPending[path];
            return console.error('Seed:', data.error);
        } else {
            if (document.body.contains(item)) {
                seedNavRecord(pane, seedNavPlace(pane), item);
            };
            __PS_MV_REG = [];
            return seedRefresh(item, data);
        };
    });
};
seedNavOperations['carrying:seek'] = function (context, args) {
    var carry = seedCarrying[seedPanePath(context.pane)];
    if (carry) {
        var step = (function () {
            switch (args[0]) {
            case 'previous':
                return -1;
            case 'next':
                return 1;
            default:
                return 0;
            };
        })();
        if (step !== 0) {
            var gaps = seedSortGaps(carry);
            var index = step + gaps.indexOf(carry.gap);
            carry.gap = gaps[Math.max(0, Math.min(gaps.length - 1, index))];
            seedSortMark(carry);
            seedAnnounce(seedSortWhere(carry));
        };
    };
    __PS_MV_REG = [];
    return true;
};
seedNavOperations['carrying:place'] = function (context) {
    var pane18 = context.pane;
    var carry = seedCarrying[seedPanePath(pane18)];
    if (carry) {
        var items = seedSortItems(carry.sequence, pane18);
        var gap19 = carry.gap;
        if (gap19 === carry.origin) {
            seedSortEnd(pane18, 'Put back.');
        } else {
            var before = gap19 < items.length ? seedSortKey(items[gap19]) : null;
            seedSortEnd(pane18, 'Placed.');
            seedSortSend(pane18, carry.sequence, carry.item, before);
        };
    };
    __PS_MV_REG = [];
    return true;
};
seedNavOperations['carrying:cancel'] = function (context) {
    seedSortEnd(context.pane, 'Put back.');
    __PS_MV_REG = [];
    return true;
};
function seedSortDropGap(index, edge) {
    return edge === 'bottom' || edge === 'right' ? index + 1 : index;
};
function seedSortShowDrag(pane, sequence, source, gap) {
    var items = seedSortItems(sequence, pane);
    var origin = items.indexOf(source);
    __PS_MV_REG = [];
    return seedSortMark({ pane : pane,
                          sequence : sequence,
                          item : source,
                          origin : origin,
                          gap : gap === origin + 1 ? origin : gap,
                          count : items.length
                        });
};
function seedSortDropped(pane, sequence, source, index, edge) {
    var items = seedSortItems(sequence, pane);
    var origin = items.indexOf(source);
    var gap = seedSortDropGap(index, edge);
    seedSortUnmark(sequence);
    if (!(origin < 0 || gap === origin || gap === origin + 1)) {
        seedAnnounce('Placed.');
        __PS_MV_REG = [];
        return seedSortSend(pane, sequence, source, gap < items.length ? seedSortKey(items[gap]) : null);
    };
};
function seedSortBind(sequence) {
    var pane = seedPane(sequence);
    var edges = 'horizontal' === sequence.dataset.seedSortAxis ? ['left', 'right'] : ['top', 'bottom'];
    var items = seedSortItems(sequence, pane);
    __PS_MV_REG = [];
    return dndCombine.apply(this, items.map(function (item, index) {
        __PS_MV_REG = [];
        return dndCombine(draggable({ element : item,
                                      dragHandle : item.querySelector('.mfn-drag-handle'),
                                      canDrag : function () {
            __PS_MV_REG = [];
            return !seedSortPending[seedPanePath(pane)];
        },
                                      getInitialData : function () {
            return { seedSort : sequence };
        },
                                      onDragStart : function () {
            seedSortEnd(pane, 'Put back.');
            __PS_MV_REG = [];
            return seedSortShowDrag(pane, sequence, item, index);
        },
                                      onDrop : function () {
            __PS_MV_REG = [];
            return seedSortUnmark(sequence);
        }
                                    }), dropTargetForElements({ element : item,
                                                                canDrop : function (args) {
            return sequence === args.source.data.seedSort;
        },
                                                                getData : function (args) {
            __PS_MV_REG = [];
            return attachClosestEdge({  }, { input : args.input,
                                             element : args.element,
                                             allowedEdges : edges
                                           });
        },
                                                                onDrag : function (args) {
            __PS_MV_REG = [];
            return seedSortShowDrag(pane, sequence, args.source.element, seedSortDropGap(index, extractClosestEdge(args.self.data)));
        },
                                                                onDrop : function (args) {
            __PS_MV_REG = [];
            return seedSortDropped(pane, sequence, args.source.element, index, extractClosestEdge(args.self.data));
        }
                                                              }));
    }));
};
function seedSortBindAll() {
    if (window.draggable && window.dropTargetForElements && window.dndCombine && window.attachClosestEdge && window.extractClosestEdge) {
        seedSortBindings = seedSortBindings.filter(function (binding) {
            if (document.body.contains(binding.sequence)) {
                return true;
            } else {
                binding.release();
                return false;
            };
        });
        return document.querySelectorAll('[data-seed-sort]').forEach(function (sequence) {
            __PS_MV_REG = [];
            return !seedSortBindings.some(function (binding) {
                return sequence === binding.sequence;
            }) ? seedSortBindings.push({ sequence : sequence, release : seedSortBind(sequence) }) : null;
        });
    };
};
function getDropIndicator(edge, gap) {
    var strokeSize = 2;
    var terminalSize = 8;
    var lineOffset = 'calc(-0.5 * (' + gap + ' + ' + strokeSize + 'px))';
    var orientation = (function () {
        switch (edge) {
        case 'top':
            return 'horizontal';
        case 'bottom':
            return 'horizontal';
        case 'left':
            return 'vertical';
        case 'right':
            return 'vertical';
        };
    })();
    var element = document.createElement('div');
    var offsetToAlign = (terminalSize - strokeSize) / 2;
    element.setAttribute('data-edge', edge);
    element.classList.add('drop-marker');
    __PS_MV_REG = [];
    return element;
};
function pushForm(item, formList) {
    return formList.push(item);
};
function submitForms(formList) {
    return formList.forEach(function (form) {
        return htmx.trigger(form, 'submit');
    });
};
function ejoin(base, event) {
    if (!('undefined' === typeof(event) || 'undefined' === typeof(event.detail))) {
        var _js20 = Object.keys(event.detail);
        var _js22 = _js20.length;
        for (var _js21 = 0; _js21 < _js22; _js21 += 1) {
            var k = _js20[_js21];
            if (!(k === 'elt' || 'undefined' === typeof(event.detail[k]))) {
                base[k] = event.detail[k];
            };
        };
    };
    __PS_MV_REG = [];
    return base;
};
var derivePoints = function (ent, chart) {
    __PS_MV_REG = [];
    return [!ent.layerPoints || !ent.layerPoints[0] || 'undefined' === typeof(ent.layerPoints[0]) ? chart.toDomCoords(ent.points[0][0], ent.points[0][1]) : ent.layerPoints[0], !ent.layerPoints || !ent.layerPoints[1] || 'undefined' === typeof(ent.layerPoints[1]) ? chart.toDomCoords(ent.points[1][0], ent.points[1][1]) : ent.layerPoints[1]];
};
var drawLine = function (ctx, ent, chart, points) {
    ctx.lineWidth = 0.5 + 0.5 * ent.weight;
    if (ent.inFlux && 'false' !== ent.inFlux) {
        ctx.lineWidth = 1.25 * ctx.lineWidth;
    };
    ctx.beginPath();
    var points23 = points ? points : derivePoints(ent, chart);
    var circleRadius = 5;
    ctx.moveTo(points23[0][0], points23[0][1]);
    ctx.lineTo(points23[1][0], points23[1][1]);
    ctx.closePath();
    ctx.stroke();
    if (ent.inFlux && 'false' !== ent.inFlux) {
        var diffs = [[points23[0][0] - points23[1][0], points23[0][1] - points23[1][1]], [points23[1][0] - points23[0][0], points23[1][1] - points23[0][1]]];
        var ri = [Math.sign(diffs[0][1]) * Math.acos(diffs[0][0] / Math.sqrt(Math.pow(diffs[0][0], 2) + Math.pow(diffs[0][1], 2))), Math.sign(diffs[1][1]) * Math.acos(diffs[1][0] / Math.sqrt(Math.pow(diffs[1][0], 2) + Math.pow(diffs[1][1], 2)))];
        ctx.strokeStyle = 'black';
        ctx.fillStyle = 'black';
        ctx.lineWidth = 0.5;
        ctx.beginPath();
        ctx.arc(points23[0][0], points23[0][1], 1, 0, Math.PI * 2, true);
        ctx.fill();
        ctx.beginPath();
        ctx.arc(points23[1][0], points23[1][1], 1, 0, Math.PI * 2, true);
        ctx.fill();
        ctx.beginPath();
        ctx.arc(points23[0][0], points23[0][1], circleRadius, -Math.PI + (ri[0] - Math.PI * 0.2), -Math.PI + (ri[0] + Math.PI * 0.2), true);
        ctx.stroke();
        ctx.beginPath();
        ctx.arc(points23[1][0], points23[1][1], circleRadius, -Math.PI + (ri[1] - Math.PI * 0.2), -Math.PI + (ri[1] + Math.PI * 0.2), true);
        ctx.stroke();
    };
    ctx.strokeStyle = 'black';
    __PS_MV_REG = [];
    return ctx.lineWidth = 1;
};
var intersectLine = function (ent, chart, point, callback) {
    var linePoints = [chart.toDomCoords(ent.points[0][0], ent.points[0][1]), chart.toDomCoords(ent.points[1][0], ent.points[1][1])];
    var margin = 8;
    if (!(point[0] > linePoints[0][0] + margin && point[0] > linePoints[1][0] + margin || point[0] < linePoints[0][0] - margin && point[0] < linePoints[1][0] - margin || point[1] > linePoints[0][1] + margin && point[1] > linePoints[1][1] + margin || point[1] < linePoints[0][1] - margin && point[1] < linePoints[1][1] - margin)) {
        var ratio = (linePoints[0][1] - linePoints[1][1]) / (linePoints[1][0] - linePoints[0][0]);
        var xPos = point[0] - linePoints[0][0];
        var crossY = Math.abs(xPos * ratio - linePoints[0][1]);
        __PS_MV_REG = [];
        return 8 > Math.abs(crossY - point[1]) ? callback(ent) : null;
    };
};
if ('undefined' === typeof drawMethods) {
    var drawMethods = { line : { draw : drawLine, intersect : intersectLine },
                        retraceX : { draw : function (ctx, ent, chart) {
        var points = derivePoints(ent, chart);
        drawLine(ctx, ent, chart, points);
        ctx.strokeStyle = 'blue';
        ctx.lineWidth = 1;
        var xOrigin = points[0][0] < points[1][0] ? points[0][0] : points[1][0];
        var xInterval = points[0][0] - points[1][0];
        var _js24 = ent.ratios[0];
        var _js26 = _js24.length;
        for (var _js25 = 0; _js25 < _js26; _js25 += 1) {
            var ratio = _js24[_js25];
            var xLevel = points[0][0] < points[1][0] ? xOrigin - ratio * xInterval : xOrigin + ratio * xInterval;
            ctx.beginPath();
            ctx.moveTo(xLevel, 0);
            ctx.lineTo(xLevel, ctx.canvas.height);
            ctx.closePath();
            ctx.stroke();
        };
        ctx.strokeStyle = 'black';
        __PS_MV_REG = [];
        return ctx.lineWidth = 1.5;
    }, intersect : intersectLine },
                        retraceY : { draw : function (ctx, ent, chart) {
        var points = derivePoints(ent, chart);
        drawLine(ctx, ent, chart, points);
        ctx.strokeStyle = 'red';
        ctx.lineWidth = 1;
        var xOrigin = points[0][0] < points[1][0] ? points[0][0] : points[1][0];
        var yOrigin = points[0][1] < points[1][1] ? points[0][1] : points[1][1];
        var yInterval = points[0][1] - points[1][1];
        var _js27 = ent.ratios[1];
        var _js29 = _js27.length;
        for (var _js28 = 0; _js28 < _js29; _js28 += 1) {
            var ratio = _js27[_js28];
            var yLevel = points[0][1] < points[1][1] ? yOrigin - ratio * yInterval : yOrigin + ratio * yInterval;
            ctx.beginPath();
            ctx.moveTo(xOrigin, yLevel);
            ctx.lineTo(ctx.canvas.width, yLevel);
            ctx.closePath();
            ctx.stroke();
        };
        ctx.strokeStyle = 'black';
        __PS_MV_REG = [];
        return ctx.lineWidth = 1.5;
    }, intersect : intersectLine }
                      };
};
if ('undefined' === typeof candlestickChartEntityTemplates) {
    var candlestickChartEntityTemplates = { line : {  },
                                            retraceX : { ratios : [[0, 0.382, 0.618, 1]] },
                                            retraceY : { ratios : [[], [0, 0.236, 0.382, 0.5, 0.618, 0.764, 1]] }
                                          };
};
function commitEntities(mode, callback) {
    __PS_MV_REG = [];
    return fetchContact(null, mode, { entities : 0 === mode.entitiesInFlux.length ? [0] : mode.entitiesInFlux }, function (data) {
        console.log('en', mode.entities, data, mode.linkedBranchId);
        mode.entities = data;
        htmx.trigger('#' + mode.linkedBranchId, 'reload');
        return callback ? callback() : null;
    });
};
function interactorMousewheel(mode) {
    return function (event, chart, context) {
        if (event.shiftKey) {
            var priceRange = chart.yAxisRange();
            var priceInterval = priceRange[0] - priceRange[1];
            var zoomInterval = 0.05 * priceInterval;
            var wheelDelta = 0 < event.deltaY ? 1 : -1;
            return chart.updateOptions({ dateWindow : chart.xAxisRange(), valueRange : [1 === wheelDelta ? priceRange[0] - zoomInterval : priceRange[0] + zoomInterval, priceRange[1]] });
        } else {
            var timeRange = chart.xAxisRange();
            var timeInterval = timeRange[1] - timeRange[0];
            var zoomInterval30 = 0.05 * timeInterval;
            var wheelDelta31 = 0 < event.deltaY ? 1 : -1;
            return chart.updateOptions({ dateWindow : [1 === wheelDelta31 ? timeRange[0] - zoomInterval30 : timeRange[0] + zoomInterval30, timeRange[1]], valueRange : chart.yAxisRange() });
        };
    };
};
function interactorMousedown(mode) {
    return function (event, g, context) {
        mode.mousedown = true;
        var canvasCoords = [event.layerX, event.layerY];
        var domCoords = g.eventToDomCoords(event);
        var entitiesCount = mode.entities.length;
        switch (mode.interaction) {
        case 'select':
            var entityClicked = false;
            var _js32 = entitiesCount - 1;
            for (var entix = 0; entix <= _js32; entix += 1) {
                self.drawMethods.line.intersect(mode.entities[entix], mode.chart, domCoords, function (ent) {
                    entityClicked = true;
                    ent.layerPoints = [g.toDomCoords(ent.points[0][0], ent.points[0][1]), g.toDomCoords(ent.points[1][0], ent.points[1][1])];
                    console.log('lp1', ent.layerPoints);
                    if (ent.inFlux && 'false' !== ent.inFlux) {
                        if (8 > Math.abs(ent.layerPoints[0][0] - domCoords[0]) && 8 > Math.abs(ent.layerPoints[0][1] - domCoords[1])) {
                            ent.pointsInFlux.push(0);
                        } else {
                            if (8 > Math.abs(ent.layerPoints[1][0] - domCoords[0]) && 8 > Math.abs(ent.layerPoints[1][1] - domCoords[1])) {
                                ent.pointsInFlux.push(1);
                            };
                        };
                    };
                    if (!ent.inFlux || 'false' === ent.inFlux) {
                        ent.inFlux = true;
                        __PS_MV_REG = [];
                        return mode.entitiesInFlux.push(ent);
                    } else {
                        __PS_MV_REG = [];
                        return null;
                    };
                });
            };
            if (!entityClicked) {
                mode.entitiesInFlux = [];
                var _js33 = mode.entities;
                var _js35 = _js33.length;
                for (var _js34 = 0; _js34 < _js35; _js34 += 1) {
                    var ent = _js33[_js34];
                    ent.inFlux = false;
                };
            };
            mode.movingFrom = canvasCoords;
            if (0 === mode.entitiesInFlux.length) {
                context.initializeMouseDown(event, g, context);
                return window.Dygraph.startPan(event, g, context);
            } else {
                return g.drawGraph_();
            };
        case 'draw':
            var timeInterval = g.rawData_[1][0] - g.rawData_[0][0];
            var dataPos = g.toDataCoords(domCoords[0], domCoords[1]);
            var remainder = (dataPos[0] % timeInterval + timeInterval) % timeInterval;
            if (0 !== remainder) {
                dataPos[0] -= remainder;
            };
            var thisDate = new Date();
            var base = { type : mode.drawEntity,
                         inFlux : true,
                         name : 'obj-' + thisDate.getTime(),
                         points : [[dataPos[0], dataPos[1]], [dataPos[0], dataPos[1]]],
                         pointsInFlux : []
                       };
            var newEntity = Object.assign({  }, base, candlestickChartEntityTemplates[mode.drawEntity]);
            mode.entitiesInFlux.push(newEntity);
            __PS_MV_REG = [];
            return mode.activeEntity = newEntity;
        };
    };
};
function interactorMouseup(mode) {
    return function (event, chart, context) {
        var self = this;
        mode.mousedown = false;
        switch (mode.interaction) {
        case 'select':
            if (context.isPanning) {
                window.Dygraph.endPan(event, chart, context);
                return chart.drawGraph_();
            } else {
                var _js36 = mode.entities;
                var _js38 = _js36.length;
                for (var _js37 = 0; _js37 < _js38; _js37 += 1) {
                    var ent = _js36[_js37];
                    if (ent.inFlux && 'false' !== ent.inFlux) {
                        ent.points[0] = chart.toDataCoords(ent.layerPoints[0][0], ent.layerPoints[0][1]);
                        ent.points[1] = chart.toDataCoords(ent.layerPoints[1][0], ent.layerPoints[1][1]);
                        ent.layerPoints = null;
                        ent.pointsInFlux = [];
                    };
                };
                return chart.drawGraph_();
            };
        case 'draw':
            mode.activeEntity = null;
            mode.interaction = 'select';
            __PS_MV_REG = [];
            return commitEntities(mode, function () {
                return chart.drawGraph_();
            });
        };
    };
};
function interactorMousemove(mode) {
    return function (event, chart, context) {
        var self = this;
        var tempCanvas = chart.canvas_ctx_;
        if (mode.mousedown) {
            switch (mode.interaction) {
            case 'select':
                if (0 === mode.entitiesInFlux.length) {
                    return context.isPanning ? window.Dygraph.movePan(event, chart, context) : chart.drawGraph_();
                } else {
                    var movingFrom39 = mode.movingFrom;
                    tempCanvas.clearRect(0, 0, chart.canvas_.width, chart.canvas_.height);
                    var _js40 = mode.entitiesInFlux;
                    var _js42 = _js40.length;
                    for (var _js41 = 0; _js41 < _js42; _js41 += 1) {
                        var ent = _js40[_js41];
                        if (0 === ent.pointsInFlux.length) {
                            ent.layerPoints = [[ent.layerPoints[0][0] - (movingFrom39[0] - event.layerX), ent.layerPoints[0][1] - (movingFrom39[1] - event.layerY)], [ent.layerPoints[1][0] - (movingFrom39[0] - event.layerX), ent.layerPoints[1][1] - (movingFrom39[1] - event.layerY)]];
                        } else {
                            var timeInterval = chart.rawData_[1][0] - chart.rawData_[0][0];
                            var domCoords = chart.eventToDomCoords(event);
                            var dataPos = chart.toDataCoords(domCoords[0], domCoords[1]);
                            var remainder = (dataPos[0] % timeInterval + timeInterval) % timeInterval;
                            if (0 !== remainder) {
                                dataPos[0] -= remainder;
                            };
                            var columnValue = chart.getValue(dataPos[0], 1);
                            var cvals = [Math.floor(chart.toDomYCoord(chart['rawData_'][dataPos[0]][2])), Math.floor(chart.toDomYCoord(chart['rawData_'][dataPos[0]][3]))];
                            var _js43 = ent.pointsInFlux;
                            var _js45 = _js43.length;
                            for (var _js44 = 0; _js44 < _js45; _js44 += 1) {
                                var point = _js43[_js44];
                                ent['layerPoints'][point] = [event.layerX, event.layerY];
                                if (8 > Math.abs(cvals[0] - ent['layerPoints'][point][1])) {
                                    ent['layerPoints'][point][1] = cvals[0];
                                } else {
                                    if (8 > Math.abs(cvals[1] - ent['layerPoints'][point][1])) {
                                        ent['layerPoints'][point][1] = cvals[1];
                                    };
                                };
                            };
                        };
                        mode.movingFrom = [event.layerX, event.layerY];
                        drawMethods[ent.type]['draw'](tempCanvas, ent, chart);
                    };
                    __PS_MV_REG = [];
                    return;
                };
            case 'draw':
                var timeInterval43 = chart.rawData_[1][0] - chart.rawData_[0][0];
                var domCoords44 = chart.eventToDomCoords(event);
                var dataPos45 = chart.toDataCoords(domCoords44[0], domCoords44[1]);
                var remainder46 = (dataPos45[0] % timeInterval43 + timeInterval43) % timeInterval43;
                var ent47 = mode.activeEntity;
                if (0 !== remainder46) {
                    dataPos45[0] -= remainder46;
                };
                ent47.points[1] = [dataPos45[0], dataPos45[1]];
                tempCanvas.clearRect(0, 0, chart.canvas_.width, chart.canvas_.height);
                __PS_MV_REG = [];
                return drawMethods[ent47.type]['draw'](tempCanvas, ent47, chart);
            };
        };
    };
};
function getCandlePlotter(mode) {
    return function (e) {
        if (0 !== e.seriesIndex) {
            var self = this;
            var setCount = e.seriesCount;
            window.bla = e.allSeriesPoints;
            if (4 !== setCount) {
                return console.log('Error: Exactly 4 prices each point must be provided for the candle chart.');
            } else {
                var prices = [];
                var sets = e.allSeriesPoints;
                var area = e.plotArea;
                var ctx = e.drawingContext;
                var candleMaxSpacing = 3;
                var barCount = (range = e.dygraph.xAxisRange(), counting = false, length = 0, ((function () {
                    var _js48 = sets[0];
                    var _js50 = _js48.length;
                    for (var _js49 = 0; _js49 < _js50; _js49 += 1) {
                        var point = _js48[_js49];
                        if (!counting && point.xval > range[0]) {
                            counting = true;
                        };
                        if (counting && point.xval > Math.floor(range[1])) {
                            counting = false;
                        };
                        if (counting) {
                            length += 1;
                        };
                    };
                })(), length));
                var viewWidth = e.dygraph.getArea().w;
                var barWidth = Math.max(1, 0.7 * (viewWidth / barCount));
                var upFillStyle = 'rgba(38,139,210,1.0)';
                var upStrokeStyle = 2 < barWidth ? 'rgba(38,139,210,1.0)' : 'rgba(38,139,210,0.6)';
                var downFillStyle = 'rgba(220,50,47,1.0)';
                var downStrokeStyle = 2 < barWidth ? 'rgba(220,50,47,1.0)' : 'rgba(220,50,47,0.6)';
                ctx.lineWidth = 0.6;
                var _js51 = sets[0].length - 1;
                for (var p = 0; p <= _js51; p += 1) {
                    var price = { open : sets[0][p]['yval'],
                                  high : sets[1][p]['yval'],
                                  low : sets[2][p]['yval'],
                                  close : sets[3][p]['yval'],
                                  openY : sets[0][p]['y'],
                                  highY : sets[1][p]['y'],
                                  lowY : sets[2][p]['y'],
                                  closeY : sets[3][p]['y']
                                };
                    var topY = area.y + area.h * price.highY;
                    var bottomY = area.y + area.h * price.lowY;
                    var centerX = area.x + area.w * sets[0][p]['x'];
                    var bodyY = null;
                    var bodyHeight = null;
                    prices.push(price);
                    ctx.beginPath();
                    ctx.moveTo(centerX, topY);
                    ctx.lineTo(centerX, bottomY);
                    ctx.closePath();
                    if (price.open > price.close) {
                        ctx.fillStyle = downFillStyle;
                        ctx.strokeStyle = downStrokeStyle;
                        bodyY = area.y + area.h * price.openY;
                    } else {
                        ctx.fillStyle = upFillStyle;
                        ctx.strokeStyle = upStrokeStyle;
                        bodyY = area.y + area.h * price.closeY;
                    };
                    ctx.stroke();
                    bodyHeight = area.h * Math.abs(price.openY - price.closeY);
                    ctx.fillRect(centerX - barWidth / 2, bodyY, barWidth, bodyHeight);
                };
                ctx.strokeStyle = 'black';
                ctx.lineWidth = 1.5;
                var _js52 = mode.entities;
                var _js54 = _js52.length;
                for (var _js53 = 0; _js53 < _js54; _js53 += 1) {
                    var ent = _js52[_js53];
                    if (!(mode.mousedown && ent.inFlux)) {
                        drawMethods[ent.type]['draw'](ctx, ent, mode.chart);
                    };
                };
            };
        };
    };
};