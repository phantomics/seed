// templates.test.js
//
// Tests, run in Node, of the overlay templates seed.mod.fin-chart compiles
// for KLineChart (SEED-D132).  The Lisp test that runs them first writes
// two fixtures: fixtures/templates.js, the script of the helpers and the
// templates, and fixtures/cases.json, figures with the shapes the
// evaluator in Lisp derives for them.
//
// - Agreement: each template's shapes function, given a figure's points
//   and parameters as the client has them, derives the evaluator's shapes,
//   within the error of double floats.
// - Pixels: each template's createPointFigures, given stub axes and a stub
//   list of bars whose rule is stated here, draws where that rule places
//   its shapes.  KLineChart itself is not loaded: it draws on a canvas,
//   which Node does not have.

'use strict';

const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const fixtures = path.join(__dirname, 'fixtures');
const context = {};
vm.createContext(context);
vm.runInContext(fs.readFileSync(path.join(fixtures, 'templates.js'), 'utf8'), context);
const templates = context.seedFinChartTemplates;
const cases = JSON.parse(fs.readFileSync(path.join(fixtures, 'cases.json'), 'utf8'));

// Numbers agree within the error of double floats: relative to their size,
// with an absolute floor for numbers near zero.
function near(actual, expected) {
  return Math.abs(actual - expected) <= 1e-9 * Math.max(1, Math.abs(expected));
}

function assertShapesAgree(actual, expected, label) {
  assert.strictEqual(actual.length, expected.length, `${label}: the number of shapes`);
  expected.forEach((shape, index) => {
    const got = actual[index];
    assert.deepStrictEqual(Object.keys(got).sort(), Object.keys(shape).sort(),
                           `${label}, shape ${index}: its properties`);
    for (const key of Object.keys(shape)) {
      const want = shape[key];
      if (Array.isArray(want)) {
        assert.ok(near(got[key][0], want[0]) && near(got[key][1], want[1]),
                  `${label}, shape ${index}, ${key}: ${JSON.stringify(got[key])} for ${JSON.stringify(want)}`);
      } else if (typeof want === 'number') {
        assert.ok(near(got[key], want), `${label}, shape ${index}, ${key}: ${got[key]} for ${want}`);
      } else {
        assert.strictEqual(got[key], want, `${label}, shape ${index}, ${key}`);
      }
    }
  });
}

test('every compiled template derives the evaluator\'s shapes', () => {
  assert.ok(cases.length > 0, 'the fixture holds cases');
  for (const c of cases) {
    const template = templates[c.template];
    assert.ok(template, `a template named ${c.template}`);
    assertShapesAgree(template.seedShapes(c.points, c.params), c.expected,
                      `${c.template} at ${JSON.stringify(c.points)}`);
  }
});

// The stub chart: three daily bars, the third two days after the second;
// a bar index i at x = 100 + 50i; a value v at y = 400 - 2v; a pane 800
// wide and 600 high; and prices to two places.
const DAY = 86400000;
const T0 = Date.UTC(2011, 11, 6);
const bars = [{ timestamp: T0 }, { timestamp: T0 + DAY }, { timestamp: T0 + 3 * DAY }];
const chart = { getDataList: () => bars, getSymbol: () => ({ pricePrecision: 2 }) };
const xAxis = { convertToPixel: (index) => 100 + 50 * index };
const yAxis = { convertToPixel: (value) => 400 - 2 * value };
const bounding = { width: 800, height: 600 };

// Objects made in the templates' context have that context's prototypes, so
// results are compared as plain data, through JSON.
function plain(value) {
  return JSON.parse(JSON.stringify(value));
}

function figures(name, points, extendData, coordinates) {
  return plain(templates[name].createPointFigures({
    chart, xAxis, yAxis, bounding,
    overlay: { points: points.map(([timestamp, value]) => ({ timestamp, value })), extendData },
    coordinates: coordinates || [],
  }));
}

function ends(figure) {
  return figure.attrs.coordinates.map(({ x, y }) => [x, y]);
}

test('a time on a bar falls on the bar\'s index', () => {
  const [line] = figures('seed-trend-line', [[T0, 100], [T0 + 3 * DAY, 150]], {});
  assert.deepStrictEqual(ends(line), [[100, 200], [200, 100]]);
});

test('a time between bars falls between their indices, across a gap by its time', () => {
  // Two days after the first bar is halfway through the gap between the
  // second bar and the third: index 1.5.
  const [text] = figures('seed-note', [[T0 + 2 * DAY, 100]], { text: 'Gap' });
  assert.strictEqual(text.type, 'text');
  assert.strictEqual(text.attrs.x, 175);
  assert.strictEqual(text.attrs.y, 200);
  assert.strictEqual(text.attrs.text, 'Gap');
});

test('a time beyond the bars is placed by the nearest interval', () => {
  // A day before the first bar, at the first interval of a day: index -1.
  // Two days after the last, at the last interval of two days: index 3.
  const [line] = figures('seed-trend-line', [[T0 - DAY, 100], [T0 + 5 * DAY, 100]], {});
  assert.deepStrictEqual(ends(line), [[50, 200], [250, 200]]);
});

test('an extension runs to the edge of the pane', () => {
  // From (100, 200) to (150, 180): rightward, the line meets the top edge
  // at x = 600 before the right edge; leftward, the left edge at y = 240.
  const right = figures('seed-trend-line', [[T0, 100], [T0 + DAY, 110]], { extend: 'right' })[0];
  assert.deepStrictEqual(ends(right), [[100, 200], [600, 0]]);
  const both = figures('seed-trend-line', [[T0, 100], [T0 + DAY, 110]], { extend: 'both' })[0];
  assert.deepStrictEqual(ends(both), [[0, 240], [600, 0]]);
  const left = figures('seed-trend-line', [[T0 + DAY, 110], [T0, 100]], { extend: 'left' })[0];
  assert.deepStrictEqual(ends(left), [[0, 240], [150, 180]]);
});

test('a level in time runs the height of the pane', () => {
  // The time retracement's 0% level, at the first bar: x = 100, from the
  // foot of the pane to its top.
  const [, level] = figures('seed-time-retracement', [[T0, 100], [T0 + DAY, 110]], { levels: [0] });
  assert.deepStrictEqual(ends(level), [[100, 600], [100, 0]]);
});

test('circles and rectangles are drawn in pixels', () => {
  const [circle] = figures('seed-circles', [[T0, 100], [T0 + DAY, 100]], { radii: [100] });
  assert.deepStrictEqual(circle, { type: 'circle', attrs: { x: 100, y: 200, r: 50 } });
  const [box] = figures('seed-boxes', [[T0 + DAY, 110], [T0, 100]], { sizes: [100] });
  assert.deepStrictEqual(box, { type: 'rect', attrs: { x: 100, y: 180, width: 50, height: 20 } });
});

test('labels show their parts in the series\' precision', () => {
  // The 61.8% level of a move from 100 to 200, measured back from its end.
  const drawn = figures('seed-price-retracement', [[T0, 100], [T0 + 3 * DAY, 200]], { levels: [61.8] });
  const label = drawn.find((figure) => figure.type === 'text');
  assert.strictEqual(label.attrs.text, '138.20 (61.8%)');
  assert.strictEqual(label.ignoreEvent, true);
  const labelled = figures('seed-labelled-levels', [[T0, 100], [T0 + DAY, 100]], { levels: [50] })
    .filter((figure) => figure.type === 'text').map((figure) => figure.attrs.text);
  assert.deepStrictEqual(labelled, ['100.00 (50.0%) 2011-12-06', '100.00 2011-12-06']);
});

test('an overlay\'s parameters take the template\'s defaults where it has none', () => {
  // The price retracement's segment and seven levels, each with a label.
  assert.strictEqual(figures('seed-price-retracement', [[T0, 100], [T0 + DAY, 110]]).length, 15);
  const right = figures('seed-channel', [[T0, 100], [T0 + DAY, 110], [T0, 120]], { extend: 'right' });
  assert.strictEqual(right.length, 2, 'the channel\'s default lines, 0% and 100%');
  assert.deepStrictEqual(plain(templates['seed-trend-line'].seedDefaults), { extend: 'none' });
});

test('a figure still being drawn is a line through the points it has', () => {
  const coordinates = [{ x: 10, y: 20 }, { x: 30, y: 40 }];
  assert.deepStrictEqual(figures('seed-trend-line', [[T0, 100]], {}, coordinates),
                         [{ type: 'line', attrs: { coordinates } }]);
  assert.deepStrictEqual(figures('seed-trend-line', [], {}, [{ x: 10, y: 20 }]), []);
});
