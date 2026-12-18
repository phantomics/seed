// component.test.js
//
// Tests, run in Node, of the chart component seedChart (SEED-D138), which
// seed.mod.fin-chart adds to the client.  The Lisp test that runs them
// writes fixtures/templates.js and fixtures/component.js.  The component
// runs here against stubs that record what it asks of them: Alpine, which
// it registers itself with; KLineChart; and the client's seedParams and
// fetchContact, through which it loads its data from its branch.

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
  const context = {
    Alpine: { data: (name, factory) => { components[name] = factory; } },
    klinecharts: {
      registerOverlay: (template) => calls.push(['registerOverlay', template.name]),
      init: (element) => {
        const chart = {
          element,
          calls: [],
          setSymbol(symbol) { this.calls.push(['setSymbol', symbol]); },
          setPeriod(period) { this.calls.push(['setPeriod', period]); },
          setFormatter(formatter) { this.formatter = formatter; this.calls.push(['setFormatter']); },
          setDataLoader(loader) { this.loader = loader; this.calls.push(['setDataLoader']); },
          createOverlay(overlay) { this.calls.push(['createOverlay', overlay]); },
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
  };
  vm.createContext(context);
  __PS_MV_REG_define(context);
  vm.runInContext(fs.readFileSync(path.join(fixtures, 'templates.js'), 'utf8'), context);
  vm.runInContext(fs.readFileSync(path.join(fixtures, 'component.js'), 'utf8'), context);
  return { calls, charts, components, replies, context };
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
