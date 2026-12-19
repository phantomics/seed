// component.test.js
//
// Tests, run in Node, of the chart component seedChart (SEED-D138), which
// seed.mod.fin-chart adds to the client.  The Lisp test that runs them
// writes fixtures/templates.js and fixtures/component.js.  The component
// runs here against stubs that record what it asks of them: Alpine, which
// it registers itself with; KLineChart; the client's seedParams and
// fetchContact, through which it loads its data from its branch; and, for
// editing (SEED-D136), the client's queue, seedPost, its envelopes,
// seedMakeEnvelope, the reloading of a view, seedReloadView, and its
// library of operations, seedNavOperations.

'use strict';

const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const fixtures = path.join(__dirname, 'fixtures');

function plain(value) {
  return JSON.parse(JSON.stringify(value));
}

// A fresh context holding the stubs, the templates and the component.
function load() {
  const calls = [];
  const charts = [];
  const components = {};
  const replies = [];
  const posts = [];
  const reloads = [];
  const announced = [];
  const left = [];
  const context = {
    Alpine: { data: (name, factory) => { components[name] = factory; },
              $data: (element) => element.data },
    klinecharts: {
      registerOverlay: (template) => calls.push(['registerOverlay', template.name]),
      init: (element, options) => {
        const chart = {
          element,
          options,
          calls: [],
          setSymbol(symbol) { this.calls.push(['setSymbol', symbol]); },
          setPeriod(period) { this.calls.push(['setPeriod', period]); },
          setFormatter(formatter) { this.formatter = formatter; this.calls.push(['setFormatter']); },
          setDataLoader(loader) { this.loader = loader; this.calls.push(['setDataLoader']); },
          createOverlay(overlay) { this.calls.push(['createOverlay', overlay]); return overlay.id || 'drawing-1'; },
          scrollByDistance(distance) { this.calls.push(['scrollByDistance', distance]); },
          zoomAtCoordinate(scale) { this.calls.push(['zoomAtCoordinate', scale]); },
          getBarSpace() { return { bar: 8 }; },
          removeOverlay(filter) { this.calls.push(['removeOverlay', filter]); },
        };
        charts.push(chart);
        calls.push(['init', element.id]);
        return chart;
      },
      dispose: (chart) => calls.push(['dispose', chart.element.id]),
    },
    seedParams: (element) => element.params,
    fetchContact: (element, params, input, handler) => {
      calls.push(['fetchContact', element.id, plain(params), plain(input)]);
      replies.push(handler);
    },
    seedNavOperations: {},
    seedMakeEnvelope: (context, action, args, target, collection, fields, record) =>
      ({ action, args: args || {}, record: record || null, drafts: {} }),
    seedPost: (element, context, envelope, handler) => posts.push({ context: plain(context), envelope, handler }),
    seedReloadView: (system, branch) => reloads.push([system, branch]),
    seedAnnounce: (text) => announced.push(text),
    seedPanePath: (pane) => pane.path,
    seedNavLeaveWidgetMode: (path) => left.push(path),
  };
  vm.createContext(context);
  __PS_MV_REG_define(context);
  vm.runInContext(fs.readFileSync(path.join(fixtures, 'templates.js'), 'utf8'), context);
  vm.runInContext(fs.readFileSync(path.join(fixtures, 'component.js'), 'utf8'), context);
  return { calls, charts, components, replies, posts, reloads, announced, left, context };
}

// The page declares the register Parenscript keeps multiple values in.
function __PS_MV_REG_define(context) {
  vm.runInContext('var __PS_MV_REG;', context);
}

// A component as Alpine makes one: its data, with $el its element.
function component(loaded, element) {
  const data = loaded.components.seedChart();
  data.$el = element;
  return data;
}

const reply = {
  name: 'EURCAD Proto',
  precision: 2,
  period: { type: 'day', span: 1 },
  bars: [{ timestamp: 1323129600000, open: 392.54, high: 394.63, low: 389.38, close: 390.95 }],
  figures: [{ id: 'f1', template: 'seed-trend-line',
              points: [{ timestamp: 1323129600000, value: 389.38 }, { timestamp: 1323302400000, value: 395.5 }],
              parameters: { extend: 'none' } }],
};

test('the component registers itself with Alpine as seedChart', () => {
  const loaded = load();
  assert.strictEqual(typeof loaded.components.seedChart, 'function');
});

test('a chart loads its data from the branch its parameters name', () => {
  const loaded = load();
  const element = { id: 'c1', params: { system: 'abcd', branch: 'chart' } };
  component(loaded, element).init();
  const names = Object.keys(loaded.context.seedFinChartTemplates);
  assert.deepStrictEqual(loaded.calls.filter((call) => call[0] === 'registerOverlay').map((call) => call[1]),
                         names, 'every compiled template registered');
  assert.deepStrictEqual(loaded.calls.slice(-2), [
    ['init', 'c1'],
    ['fetchContact', 'c1', { system: 'abcd', branch: 'chart' }, { chart: [0] }],
  ]);
});

test('the templates are registered once, however many charts there are', () => {
  const loaded = load();
  component(loaded, { id: 'c1', params: {} }).init();
  component(loaded, { id: 'c2', params: {} }).init();
  const registered = loaded.calls.filter((call) => call[0] === 'registerOverlay').length;
  assert.strictEqual(registered, Object.keys(loaded.context.seedFinChartTemplates).length);
});

test('a chart without a branch asks nothing of one', () => {
  const loaded = load();
  component(loaded, { id: 'c1', params: {} }).init();
  assert.ok(!loaded.calls.some((call) => call[0] === 'fetchContact'));
});

test('a reply sets the chart\'s symbol, period and bars, then its figures, locked', () => {
  const loaded = load();
  component(loaded, { id: 'c1', params: { system: 'abcd', branch: 'chart' } }).init();
  loaded.replies[0](reply);
  const chart = loaded.charts[0];
  assert.deepStrictEqual(plain(chart.calls), [
    ['setSymbol', { ticker: 'EURCAD Proto', pricePrecision: 2, volumePrecision: 0 }],
    ['setPeriod', { type: 'day', span: 1 }],
    ['setDataLoader'],
  ]);
  const loads = [];
  chart.loader.getBars({ type: 'init', callback: (bars, more) => loads.push([bars, more]) });
  assert.deepStrictEqual(plain(loads), [[reply.bars, false]]);
  assert.deepStrictEqual(plain(chart.calls.slice(3)), [
    ['createOverlay', { name: 'seed-trend-line', id: 'f1', points: reply.figures[0].points,
                        extendData: { extend: 'none' }, lock: true }],
  ]);
  const more = [];
  chart.loader.getBars({ type: 'backward', callback: (bars, further) => more.push([bars, further]) });
  assert.deepStrictEqual(plain(more), [[[], false]], 'no bars beyond the series');
});

test('a chart leaving the page is disposed of', () => {
  const loaded = load();
  const data = component(loaded, { id: 'c1', params: {} });
  data.init();
  data.destroy();
  data.destroy();
  assert.deepStrictEqual(loaded.calls.filter((call) => call[0] === 'dispose'), [['dispose', 'c1']]);
});

test('a blind chart writes counts of bars wherever it would write a date', () => {
  const loaded = load();
  component(loaded, { id: 'c1', params: { system: 'abcd', branch: 'chart' } }).init();
  const origin = 946684800000;
  const day = 86400000;
  loaded.replies[0](Object.assign({}, reply, { name: '', blind: { origin, unit: day } }));
  const chart = loaded.charts[0];
  assert.deepStrictEqual(plain(chart.calls.slice(0, 2)),
                         [['setFormatter'], ['setSymbol', { ticker: '', pricePrecision: 2, volumePrecision: 0 }]],
                         'the formatter set before the data');
  const text = (timestamp, type) => chart.formatter.formatDate({ timestamp, type, template: 'YYYY-MM-DD' });
  assert.strictEqual(text(origin - 47 * day, 'xAxis'), '\u221247');
  assert.strictEqual(text(origin, 'crosshair'), '0');
  assert.strictEqual(text(origin + 3 * day, 'tooltip'), '3');
  assert.strictEqual(text(origin - day + 1000, 'xAxis'), '\u22121', 'rounded to a whole count');
});

test('a chart not viewed blind keeps the library\'s dates', () => {
  const loaded = load();
  component(loaded, { id: 'c1', params: { system: 'abcd', branch: 'chart' } }).init();
  loaded.replies[0](reply);
  assert.ok(!loaded.charts[0].calls.some((call) => call[0] === 'setFormatter'));
});

// Editing on the chart (SEED-D136, SEED-D142, SEED-D143): a reply naming
// the view that edits its figures makes them editable.

const editable = Object.assign({}, reply, {
  figures: [Object.assign({}, reply.figures[0], { fields: [['aTime', 'aValue'], ['bTime', 'bValue']] })],
  editing: { system: 'abcd', branch: 'chentity', selected: 'f2' },
  presets: [{ template: 'seed-channel', label: 'Channel' },
            { template: 'seed-note', label: 'Note' },
            { template: 'seed-trend-line', label: 'Trend line' }],
});

// An editable chart, its reply in and its bars loaded: its overlays, as
// the chart was asked to create them.
function editableChart(data = editable) {
  const loaded = load();
  const element = { id: 'c1', params: { system: 'abcd', branch: 'chart' },
                    matches: (selector) => selector === '[x-data="seedChart"]' };
  const chartData = component(loaded, element);
  element.data = chartData;
  chartData.init();
  loaded.replies[0](JSON.parse(JSON.stringify(data)));
  const chart = loaded.charts[0];
  chart.loader.getBars({ type: 'init', callback: () => {} });
  const overlays = () => chart.calls.filter((call) => call[0] === 'createOverlay').map((call) => call[1]);
  return { loaded, element, chart, overlays };
}

// Run the chart's operation NAME, with ARGS, as a press at the chart does.
function press(loaded, element, name, ...args) {
  return loaded.context.seedNavOperations['chart:' + name]({ point: element, pane: { path: '@pane' } }, args);
}

test('a chart disables KLineChart\'s hotkeys, which every chart on a page would answer', () => {
  const loaded = load();
  component(loaded, { id: 'c1', params: {} }).init();
  assert.deepStrictEqual(plain(loaded.charts[0].options), { hotkey: { enabled: false } });
});

test('an editable chart\'s figures are unlocked, and a right-click removes none of them', () => {
  const { overlays } = editableChart();
  const overlay = overlays()[0];
  assert.strictEqual(overlay.lock, false);
  let prevented = false;
  overlay.onRightClick({ preventDefault: () => { prevented = true; } });
  assert.ok(prevented, 'KLineChart\'s removal prevented');
});

test('a figure pressed on the chart is selected for its form, once, and the form\'s view reloaded', () => {
  const { loaded, overlays } = editableChart();
  overlays()[0].onSelected({});
  overlays()[0].onSelected({});
  assert.strictEqual(loaded.posts.length, 1, 'selected once');
  assert.deepStrictEqual(loaded.posts[0].context, { system: 'abcd', branch: 'chentity', selected: 'f1' });
  assert.deepStrictEqual(plain(loaded.posts[0].envelope), { action: 'select', args: { id: 'f1' }, record: null, drafts: {} });
  loaded.posts[0].handler({ ok: true });
  assert.deepStrictEqual(loaded.reloads, [['abcd', 'chentity']]);
});

test('a drag sends, after the selection, drafts of the anchors it moved, as the form presents them', () => {
  const { loaded, overlays } = editableChart();
  const overlay = overlays()[0];
  const before = { points: overlay.points.map((point) => Object.assign({}, point)) };
  overlay.onPressedMoveStart({ overlay: before });
  const after = { points: [Object.assign({}, overlay.points[0]),
                           { timestamp: 1323388800000 + 8.5 * 3600000, value: 395.996 }] };
  overlay.onPressedMoveEnd({ overlay: after });
  assert.deepStrictEqual(loaded.posts.map((post) => post.envelope.action), ['select', null],
                         'the selection first, through the queue');
  assert.deepStrictEqual(plain(loaded.posts[1].envelope),
                         { action: null, args: {}, record: 'f1',
                           drafts: { bTime: '2011-12-09T08:30:00Z', bValue: '396.00' } });
});

test('a drag that moves nothing sends no drafts', () => {
  const { loaded, overlays } = editableChart(Object.assign({}, editable,
                                                           { editing: Object.assign({}, editable.editing, { selected: 'f1' }) }));
  const overlay = overlays()[0];
  overlay.onPressedMoveStart({ overlay });
  overlay.onPressedMoveEnd({ overlay });
  assert.strictEqual(loaded.posts.length, 0);
});

test('in a blind view, a drag drafts counts of bars, to two places', () => {
  const origin = 946684800000;
  const day = 86400000;
  const blind = Object.assign({}, editable, { blind: { origin, unit: day } });
  const { loaded, overlays } = editableChart(blind);
  const overlay = overlays()[0];
  overlay.onPressedMoveStart({ overlay: { points: [{ timestamp: origin - 3 * day, value: 1 }, { timestamp: origin, value: 2 }] } });
  overlay.onPressedMoveEnd({ overlay: { points: [{ timestamp: origin - 5 * day / 3, value: 1.5 }, { timestamp: origin, value: 2 }] } });
  assert.deepStrictEqual(plain(loaded.posts[1].envelope.drafts), { aTime: '-1.67', aValue: '1.50' });
});

test('a preset\'s operation draws on the chart in its pane, and the figure drawn is sent to be created', () => {
  const { loaded, element, chart } = editableChart();
  const draw = loaded.context.seedNavOperations['chart:draw'];
  const pane = { querySelector: (selector) => (selector === '[x-data="seedChart"]' ? element : null) };
  assert.strictEqual(draw({ pane }, ['seed-price-retracement']), true);
  const drawing = chart.calls[chart.calls.length - 1][1];
  assert.strictEqual(drawing.name, 'seed-price-retracement');
  drawing.onDrawEnd({ overlay: { name: 'seed-price-retracement',
                                 points: [{ timestamp: 1323129600000, value: 389.381 },
                                          { timestamp: 1323302400000, value: 395.5 }] } });
  assert.deepStrictEqual(plain(loaded.posts[0].envelope),
                         { action: 'create', record: null, drafts: {},
                           args: { template: 'seed-price-retracement',
                                   anchors: [['2011-12-06', '389.38'], ['2011-12-08', '395.50']] } });
  loaded.posts[0].handler({ ok: true, id: 'f3' });
  assert.deepStrictEqual(loaded.reloads, [['abcd', 'chentity']], 'the form\'s view reloaded');
  assert.deepStrictEqual(loaded.calls[loaded.calls.length - 1],
                         ['fetchContact', 'c1', { system: 'abcd', branch: 'chart' }, { chart: [0] }],
                         'the chart\'s figures asked for again');
  loaded.replies[1](JSON.parse(JSON.stringify(editable)));
  assert.deepStrictEqual(plain(chart.calls.slice(-2).map((call) => call[0])), ['removeOverlay', 'createOverlay'],
                         'shown afresh, the bars left as they are');
});

test('a chart whose figures are not editable draws nothing', () => {
  const loaded = load();
  const element = { id: 'c1', params: { system: 'abcd', branch: 'chart' } };
  const chartData = component(loaded, element);
  element.data = chartData;
  chartData.init();
  loaded.replies[0](reply);
  const pane = { querySelector: () => element };
  assert.strictEqual(loaded.context.seedNavOperations['chart:draw']({ pane }, ['seed-trend-line']), false);
  assert.ok(!loaded.charts[0].calls.some((call) => call[0] === 'createOverlay'));
});

// The chart's mode (SEED-D143): engaging the chart enters it, and its
// operations act on the chart at the point.

test('a chart names its mode, which it announces when it is entered', () => {
  const { loaded, element } = editableChart();
  assert.strictEqual(element.data.keymode, 'chart');
  element.data.enterMode();
  assert.strictEqual(loaded.announced.length, 1);
});

test('the arrows pan the chart by three bars and zoom it, as KLineChart\'s hotkeys did', () => {
  const { loaded, element, chart } = editableChart();
  assert.strictEqual(press(loaded, element, 'pan', 'left'), true);
  press(loaded, element, 'pan', 'right');
  press(loaded, element, 'zoom', 'in');
  press(loaded, element, 'zoom', 'out');
  assert.deepStrictEqual(chart.calls.filter((call) => /scroll|zoom/.test(call[0])),
                         [['scrollByDistance', -24], ['scrollByDistance', 24],
                          ['zoomAtCoordinate', 1.05], ['zoomAtCoordinate', 0.95]]);
});

test('the presets are chosen in turn, each announced, and the one chosen is drawn', () => {
  const { loaded, element, chart } = editableChart();
  press(loaded, element, 'preset', 'next');
  press(loaded, element, 'preset', 'next');
  press(loaded, element, 'preset', 'next');
  press(loaded, element, 'preset', 'previous');
  assert.deepStrictEqual(loaded.announced, ['Note', 'Trend line', 'Channel', 'Trend line']);
  assert.strictEqual(press(loaded, element, 'draw'), true);
  assert.strictEqual(chart.calls[chart.calls.length - 1][1].name, 'seed-trend-line');
  assert.match(loaded.announced[loaded.announced.length - 1], /trend line/);
});

test('a preset drawn from its control becomes the one chosen', () => {
  const { loaded, element } = editableChart();
  loaded.context.seedNavOperations['chart:draw']({ pane: { querySelector: () => element } }, ['seed-note']);
  press(loaded, element, 'preset', 'next');
  assert.strictEqual(loaded.announced[loaded.announced.length - 1], 'Trend line');
});

test('Escape cancels a drawing under way, and otherwise leaves the chart\'s mode', () => {
  const { loaded, element, chart } = editableChart();
  press(loaded, element, 'draw');
  assert.strictEqual(press(loaded, element, 'cancel'), true);
  assert.deepStrictEqual(plain(chart.calls[chart.calls.length - 1]), ['removeOverlay', { id: 'drawing-1' }]);
  assert.deepStrictEqual(loaded.left, [], 'the mode kept');
  press(loaded, element, 'cancel');
  assert.deepStrictEqual(loaded.left, ['@pane']);
});

test('the selected figure is removed at once, and the chart\'s figures shown afresh', () => {
  const { loaded, element, chart } = editableChart();
  assert.strictEqual(press(loaded, element, 'remove'), true);
  assert.deepStrictEqual(plain(loaded.posts[0].envelope), { action: 'remove', args: { id: 'f2' }, record: 'f2', drafts: {} });
  loaded.posts[0].handler({ ok: true });
  assert.deepStrictEqual(loaded.reloads, [['abcd', 'chentity']]);
  assert.deepStrictEqual(loaded.calls[loaded.calls.length - 1],
                         ['fetchContact', 'c1', { system: 'abcd', branch: 'chart' }, { chart: [0] }]);
  loaded.replies[1](JSON.parse(JSON.stringify(reply)));
  assert.ok(chart.calls.some((call) => call[0] === 'removeOverlay'));
});

test('with no figure selected, nothing is removed, and that is announced', () => {
  const data = Object.assign({}, editable, { editing: { system: 'abcd', branch: 'chentity' } });
  const { loaded, element } = editableChart(data);
  assert.strictEqual(press(loaded, element, 'remove'), true);
  assert.strictEqual(loaded.posts.length, 0);
  assert.deepStrictEqual(loaded.announced, ['No figure is selected.']);
});
