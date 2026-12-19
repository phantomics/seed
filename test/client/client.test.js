// test/client/client.test.js
//
// Tests of Seed's browser client (int.js), the client side of SEED-0015's
// control protocol: gathering collections, sending drafts, the request
// queue, self-submitting fields, the editor component and list edits; of
// what the client's keyboard navigation builds on: Mousetrap, and the
// CodeMirror editor taking Seed's keys at the lowest precedence (SEED-D60);
// and of keyboard navigation itself (SEED-D38, SEED-D39, SEED-D69 to
// SEED-D71): the bindings, the walker, the banks, edit mode, and each
// pane's place, reported, kept on #main and restored.
//
// Each test loads a fresh jsdom page with the portal's own htmx and Alpine,
// lets Alpine start, then loads the client — the order of the browser,
// where Alpine has started before int.js runs — and swaps in views rendered
// by modulate2, as htmx would.  fetch is stubbed, so the tests read the
// envelopes the client posts.
//
// The views and the client are generated into fixtures/ by the
// seed.client.test ASDF system, which runs this file:
//   (asdf:test-system :seed.client.test)
// Once they are generated, `npm test` here runs this file alone.

'use strict';

const { test } = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');
const { JSDOM, VirtualConsole } = require('jsdom');

const FIXTURES = path.join(__dirname, 'fixtures');
const STATIC = path.resolve(__dirname, '../../portals/portal.demo1/ui-browser/static');
const CODEMIRROR = path.resolve(__dirname,
  '../../portals/portal.demo1/ui-browser/npm-interfaces/codemirror/build/iface.bundle.js');

function readOrExplain(file, how) {
  try { return fs.readFileSync(file, 'utf8'); }
  catch (e) { throw new Error(`${file} is missing; ${how}`); }
}

const GENERATED = 'generate it with (asdf:test-system :seed.client.test)';
const sources = {
  views: JSON.parse(readOrExplain(path.join(FIXTURES, 'views.json'), GENERATED)),
  keys: readOrExplain(path.join(FIXTURES, 'keys.json'), GENERATED),
  client: readOrExplain(path.join(FIXTURES, 'int.js'), GENERATED),
  htmx: readOrExplain(path.join(STATIC, 'htmx.min.js'), 'the portal\'s static files are needed'),
  alpine: readOrExplain(path.join(STATIC, 'alpine.js'), 'the portal\'s static files are needed'),
  mousetrap: readOrExplain(path.join(STATIC, 'mousetrap.min.js'), 'the portal\'s static files are needed'),
  codemirror: readOrExplain(CODEMIRROR, 'the CodeMirror interface\'s build is needed'),
};

const tick = (ms = 0) => new Promise(resolve => setTimeout(resolve, ms));

// Open a page.  PRAGMATIC stands in for Pragmatic drag-and-drop, recording
// its bindings in page.draggables and page.targets.  VIEWS maps the ids of
// the page's containers — header and
// frame inside the CMS pane, which declares the branch as the old panes do,
// and other outside it — to the names of rendered views.  REPLY gives the
// reply to an envelope; HOLD delays every reply until release() is called.
// #main carries the keyboard's manifest and the Alpine data the client keeps
// each pane's place in, as the page template gives them.
async function openPage({ views = {}, reply, hold = false, pragmatic = false } = {}) {
  // htmx's start-up uses XPath, which jsdom lacks; that one error is
  // expected, and any other is reported.
  const virtualConsole = new VirtualConsole();
  virtualConsole.on('jsdomError', error => {
    if (!/XPath/.test(error.message)) console.error(error);
  });
  const dom = new JSDOM(`<!DOCTYPE html><body>
    <div id="main" x-data="{ nav: { places: {}, active: null } }">
      <div id="pane" data-seed-system="demo.access" data-seed-branch="cms" data-seed-region="cms">
        <div id="header"></div><div id="frame"></div>
      </div>
      <div id="other"></div>
    </div></body>`, { runScripts: 'dangerously', pretendToBeVisual: true, virtualConsole });
  const w = dom.window, d = w.document;
  const page = { w, d, requests: [], calls: 0, triggers: [], errors: [], reads: [] };
  let release;
  const gate = hold ? new Promise(r => { release = r; }) : Promise.resolve();
  page.release = () => release && release();

  // The stub reads the envelope fetchContact posts in its input blob.
  w.fetch = (url, opts) => {
    page.calls += 1;
    const read = new Promise(resolve => {
      const reader = new w.FileReader();
      reader.onload = () => resolve(JSON.parse(reader.result));
      reader.readAsText(opts.body.get('input'));
    }).then(body => {
      page.requests.push({ url, path: opts.body.get('path'), body });
      return body;
    });
    page.reads.push(read);
    return read.then(body => gate.then(() => ({
      json: () => Promise.resolve(body.text ? { text: 'Stored body' }
                                  : (reply ? reply(body) : { ok: true })),
    })));
  };

  d.getElementById('main').setAttribute('data-seed-keys', sources.keys);
  const run = code => { const s = d.createElement('script'); s.textContent = code; d.head.appendChild(s); };
  run('var __PS_MV_REG; window.seedData = {};');
  run(sources.htmx);
  run(sources.alpine);
  run(sources.mousetrap);                 // as the page loads them, in ext.js
  await tick();                            // Alpine starts here, before the client loads
  // The editor's stub has a focusable content element, as CodeMirror's has,
  // and keeps the options it was created with.
  run(`window.createCodemirror = function (target, text, mode, options) {
         var editor = document.createElement('div'), content = document.createElement('div');
         editor.className = 'cm-editor'; content.className = 'cm-content';
         content.setAttribute('contenteditable', 'true'); content.tabIndex = 0;
         editor.appendChild(content); target.appendChild(editor);
         var view = { text: text, mode: mode, options: options || {}, contentDOM: content,
                      focus: function () { content.focus(); },
                      state: { doc: { toString: function () { return view.text; } } } };
         target._view = view; return view; };`);
  run(sources.client);
  // Pragmatic drag-and-drop, as the page's ext.js provides it, stood in for:
  // jsdom has no native drag events, so each binding is recorded, for a test
  // to call its callbacks as Pragmatic would, and its release noted.
  page.draggables = []; page.targets = [];
  if (pragmatic) {
    w.dndCombine = (...cleanups) => () => cleanups.forEach(cleanup => cleanup && cleanup());
    w.draggable = args => { page.draggables.push(args); return () => { args.released = true; }; };
    w.dropTargetForElements = args => { page.targets.push(args); return () => { args.released = true; }; };
    w.attachClosestEdge = (data, { input, allowedEdges }) =>
      ({ ...data, edge: allowedEdges.includes(input.edge) ? input.edge : null, allowedEdges });
    w.extractClosestEdge = data => data.edge;
  }
  w.seedDraftDelay = 20;                   // the editor's pause in typing, shortened
  w.htmx.trigger = (element, event) => page.triggers.push({ element, event });
  w.console.error = (...args) => page.errors.push(args.join(' '));

  // Wait until every request made so far has been read and answered.
  page.settle = async () => {
    for (let n = 0; n < 5; n += 1) { await tick(); await Promise.all(page.reads); }
  };
  // Poll for a condition, failing after a timeout.
  page.waitFor = async (predicate, what, timeout = 1000) => {
    const start = Date.now();
    while (!predicate()) {
      if (Date.now() - start > timeout) throw new Error(`timed out waiting for ${what}`);
      await tick(5);
    }
  };
  page.envelopes = () => page.requests.map(r => r.body).filter(b => 'drafts' in b);
  page.last = () => page.envelopes()[page.envelopes().length - 1];
  page.$ = selector => d.querySelector(selector);
  page.close = () => w.close();
  // Swap a rendered view into a container, as htmx does, ending with the
  // event htmx fires once the swap has settled.
  page.swap = async (id, view) => {
    d.getElementById(id).innerHTML = sources.views[view];
    await tick();                          // Alpine initialises the new elements
    d.getElementById(id).dispatchEvent(new w.Event('htmx:afterSettle', { bubbles: true }));
    await page.settle();
  };
  // The place the client keeps for the CMS pane, in #main's Alpine data.
  page.nav = () => w.Alpine.$data(d.getElementById('main')).nav;
  page.place = () => plain(page.nav().places['demo.access*cms'] || null);
  page.announced = () => (d.getElementById('seed-announce') || {}).textContent || '';

  for (const [id, view] of Object.entries(views)) await page.swap(id, view);
  return page;
}

// The navigation key of the element holding DOM focus.
const focusedKey = page => page.d.activeElement.dataset.navKey;

// Press KEY on TARGET, by default the element holding DOM focus, as a
// keydown with the codes a browser gives; MODS adds modifiers, as
// { ctrlKey: true }.  Returns the event, to read whether it was prevented.
const KEY_CODES = { ArrowLeft: 37, ArrowUp: 38, ArrowRight: 39, ArrowDown: 40, Enter: 13,
                    Escape: 27, ' ': 32, Tab: 9, F10: 121, a: 65, ContextMenu: 93 };
function pressKey(page, key, mods = {}, target = page.d.activeElement) {
  const code = KEY_CODES[key];
  const event = new page.w.KeyboardEvent('keydown', { key, keyCode: code, which: code,
                                                      bubbles: true, cancelable: true, ...mods });
  target.dispatchEvent(event);
  return event;
}

// A value compared across jsdom's realm and Node's.
const plain = value => JSON.parse(JSON.stringify(value));

test('the editor is registered after Alpine has started, and loads its text from its branch', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  const editor = page.$('[x-data="seedEditor"]');
  assert.ok(editor._view, 'the component initialised');
  assert.deepStrictEqual(page.requests[0].body, { text: [0] });
  assert.strictEqual(page.requests[0].path, 'DEMO.ACCESS*CMS');
  assert.strictEqual(page.w.Alpine.$data(editor).editor.value(), 'Stored body');
});

test('the editor is created in the language its parameters name', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  assert.strictEqual(page.$('[x-data="seedEditor"]')._view.mode, 'markdown');
});

test('a field\'s draft is sent when it changes, in a request that names no action and refreshes nothing', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  const title = page.$('input[data-seed-field="title"]');
  title.value = 'New title';
  title.dispatchEvent(new page.w.Event('change', { bubbles: true }));
  await page.settle();
  assert.strictEqual(page.last().action, null);
  assert.deepStrictEqual(page.last().drafts, { title: 'New title' });
  assert.strictEqual(page.triggers.length, 0);
});

// Records (SEED-D136): an envelope names the record of the collection
// whose fields it carries, as the collection's markup names it, so that
// the server refuses drafts for a record its view no longer edits.

test('a field\'s draft names the record of its collection', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  const title = page.$('input[data-seed-field="title"]');
  title.value = 'New title';
  title.dispatchEvent(new page.w.Event('change', { bubbles: true }));
  await page.settle();
  assert.strictEqual(page.last().record, '3');
});

test('a submission names the record of the collection it submits', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('#frame button[data-action="save"]').click();
  await page.settle();
  assert.strictEqual(page.last().collection, 'article');
  assert.strictEqual(page.last().record, '3');
});

test('a list edit names the record of its field\'s collection', async (t) => {
  const page = await openPage({ views: { frame: 'tags' } });
  t.after(page.close);
  page.$('[data-seed-list-entry]').value = 'rust';
  page.$('[data-seed-list-op="extend"]').click();
  await page.settle();
  assert.strictEqual(page.last().record, '3');
});

test('a field in no collection with a record names none', async (t) => {
  const page = await openPage({ views: { other: 'login' } });
  t.after(page.close);
  const key = page.$('input[data-seed-field="key"]');
  key.value = 'demo';
  key.dispatchEvent(new page.w.Event('change', { bubbles: true }));
  await page.settle();
  assert.strictEqual(page.last().record, null);
});

test('an editor\'s draft is sent after a pause in typing', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  const editor = page.$('[x-data="seedEditor"]');
  editor._view.text = 'Edited body';
  editor.dispatchEvent(new page.w.KeyboardEvent('keyup', { bubbles: true }));
  assert.strictEqual(page.envelopes().length, 0, 'nothing is sent before the pause');
  await page.waitFor(() => page.envelopes().length === 1, 'the editor\'s draft');
  assert.deepStrictEqual(page.last().drafts, { body: 'Edited body' });
});

test('a nested collection\'s control submits only that collection\'s fields, then refreshes', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  const status = page.$('select[data-seed-field="status"]');
  status.innerHTML = '<option>draft</option><option>published</option>';
  status.value = 'published';
  page.$('button[data-action="update-meta"]').click();
  await page.settle();
  assert.strictEqual(page.last().action, 'update-meta');
  assert.strictEqual(page.last().collection, 'meta');
  assert.deepStrictEqual(page.last().fields, { status: 'published' });
  assert.strictEqual(page.triggers.length, 1);
  assert.strictEqual(page.triggers[0].event, 'refresh');
});

test('the outer collection\'s control submits every field, the editor\'s through its accessor, with its arguments', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[x-data="seedEditor"]')._view.text = 'Edited body';
  page.$('#frame button[data-action="save"]').click();
  await page.settle();
  assert.strictEqual(page.last().collection, 'article');
  assert.deepStrictEqual(page.last().fields, { title: 'Old title', body: 'Edited body', status: '' });
  assert.deepStrictEqual(page.last().args, { index: 3 });
});

test('a control in a bank, outside the content, gathers the collection from the whole view', async (t) => {
  const page = await openPage({ views: { header: 'bank', frame: 'form' } });
  t.after(page.close);
  page.$('#header button[data-action="save"]').click();
  await page.settle();
  assert.strictEqual(page.last().collection, 'article');
  assert.deepStrictEqual(Object.keys(page.last().fields).sort(), ['body', 'status', 'title']);
});

test('a plain control posts its action alone', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('button[data-action="back"]').click();
  await page.settle();
  assert.strictEqual(page.last().action, 'back');
  assert.strictEqual(page.last().collection, null);
  assert.deepStrictEqual(page.last().fields, {});
});

test('drafts still pending travel with the next request, except those it submits', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.w.seedPending['demo.access*cms'] = { title: 'Pending title', status: 'published' };
  page.$('button[data-action="update-meta"]').click();
  await page.settle();
  assert.deepStrictEqual(page.last().drafts, { title: 'Pending title' });
  assert.deepStrictEqual(plain(page.w.seedPending['demo.access*cms']), {});
});

test('Enter in a field that submits itself submits it, with its action', async (t) => {
  const page = await openPage({ views: { other: 'login' } });
  t.after(page.close);
  const key = page.$('input[data-seed-field="key"]');
  key.value = 'demo';
  key.dispatchEvent(new page.w.KeyboardEvent('keydown', { key: 'Enter', bubbles: true }));
  await page.settle();
  assert.strictEqual(page.last().action, 'login');
  assert.strictEqual(page.last().collection, 'key');
  assert.deepStrictEqual(page.last().fields, { key: 'demo' });
});

test('clicking a field does not activate it', async (t) => {
  const page = await openPage({ views: { other: 'login' } });
  t.after(page.close);
  page.$('input[data-seed-field="key"]').click();
  await page.settle();
  assert.strictEqual(page.envelopes().length, 0);
});

test('a control whose collection has no fields in its view posts nothing', async (t) => {
  const page = await openPage({ views: { other: 'emptyBank' } });
  t.after(page.close);
  page.$('#other button').click();
  await page.settle();
  assert.strictEqual(page.envelopes().length, 0);
  assert.ok(page.errors.some(e => /no fields to submit/.test(e)));
});

test('a reply that rejects a request is reported, and refreshes nothing', async (t) => {
  const page = await openPage({ views: { frame: 'form' },
                                reply: body => (body.action ? { error: 'rejected' } : { ok: true }) });
  t.after(page.close);
  page.$('#frame button[data-action="save"]').click();
  await page.settle();
  assert.ok(page.errors.some(e => /rejected/.test(e)));
  assert.strictEqual(page.triggers.length, 0);
});

test('requests go out one at a time: a submission waits for the draft before it', async (t) => {
  const page = await openPage({ views: { other: 'login' }, hold: true });
  t.after(page.close);
  const key = page.$('input[data-seed-field="key"]');
  key.value = 'demo';
  key.dispatchEvent(new page.w.Event('change', { bubbles: true }));
  key.dispatchEvent(new page.w.KeyboardEvent('keydown', { key: 'Enter', bubbles: true }));
  await page.settle();
  assert.strictEqual(page.calls, 1, 'the submission waits while the draft is unanswered');
  page.release();
  await page.waitFor(() => page.calls === 2, 'the submission');
  await page.settle();
  assert.deepStrictEqual(page.envelopes().map(e => e.action), [null, 'login']);
});


// Controls running operations (SEED-D69): a control naming an operation
// runs it in the client's library of handlers, with its arguments, and
// posts nothing; and a view is reloaded alone, as a chart reloads its
// figures' form.

test('a control naming an operation runs it, with its arguments, and posts nothing', async (t) => {
  const page = await openPage({ views: { frame: 'operation' } });
  t.after(page.close);
  const runs = [];
  page.w.seedNavOperations['test:run'] = (context, args) => { runs.push([context, args]); return true; };
  page.$('button[data-seed-operation="test:run"]').click();
  await page.settle();
  assert.strictEqual(runs.length, 1);
  assert.deepStrictEqual(plain(runs[0][1]), ['x', 'next']);
  assert.strictEqual(runs[0][0].target, page.$('button[data-seed-operation]'));
  assert.strictEqual(runs[0][0].pane, page.$('#pane'));
  assert.strictEqual(page.envelopes().length, 0);
  assert.strictEqual(page.triggers.length, 0);
});

test('a control naming an operation the client lacks is reported', async (t) => {
  const page = await openPage({ views: { frame: 'operation' } });
  t.after(page.close);
  page.$('button[data-seed-operation]').click();
  await page.settle();
  assert.ok(page.errors.some(e => /no operation test:run/.test(e)));
  assert.strictEqual(page.envelopes().length, 0);
});

test('a view is reloaded alone, by the bodies its region loads; a view not on the page reloads the page', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  const body = page.d.createElement('div');
  body.setAttribute('hx-post', '/render/');
  page.$('#pane').appendChild(body);
  page.w.seedReloadView('demo.access', 'cms');
  assert.deepStrictEqual(page.triggers.map(trigger => [trigger.element, trigger.event]), [[body, 'reload']]);
  page.w.seedReloadView('demo.access', 'nowhere');
  assert.deepStrictEqual(page.triggers.slice(1).map(trigger => [trigger.element.id, trigger.event]),
                         [['main', 'refresh']]);
});


// Widget modes (SEED-D143): a widget whose component names a mode of its
// own, as the chart names its, enters it when it is engaged, and leaves it
// when the point leaves the widget.  The chart's component is stood in for
// by one naming a local mode the page's manifest has.

async function openWidget(keymode) {
  const page = await openPage();
  const widget = { entered: 0 };
  page.w.Alpine.data('seedChart', () => ({ keymode, enterMode() { widget.entered += 1; } }));
  await page.swap('frame', 'chart');
  widget.element = page.$('[x-data="seedChart"]');
  return { page, widget };
}

test('engaging a widget that names a mode enters it, and leaving the widget leaves it', async (t) => {
  const { page, widget } = await openWidget('carrying');
  t.after(page.close);
  widget.element.focus();
  pressKey(page, 'Enter');
  assert.deepStrictEqual(page.place().modes, ['carrying']);
  assert.strictEqual(widget.entered, 1, 'the widget told, to announce its mode');
  page.$('[data-nav-key="key"]').focus();
  assert.deepStrictEqual(page.place().modes, []);
});

test('a widget naming a mode the manifest lacks enters none', async (t) => {
  const { page, widget } = await openWidget('nowhere');
  t.after(page.close);
  widget.element.focus();
  pressKey(page, 'Enter');
  assert.deepStrictEqual(page.place().modes, []);
  assert.strictEqual(widget.entered, 0);
});


// List fields (SEED-DRAFT-classiccms-D22): a list field's value is its
// items', and adding or removing an item posts an edit of its draft, not
// an action.

test('a list field is submitted as the values of its items', async (t) => {
  const page = await openPage({ views: { frame: 'tags' } });
  t.after(page.close);
  page.$('button[data-action="update-meta"]').click();
  await page.settle();
  assert.strictEqual(page.last().collection, 'meta');
  assert.deepStrictEqual(plain(page.last().fields), { tags: ['news', 'lisp'] });
});

test('the add control posts the entry\'s text as a list edit, then refreshes', async (t) => {
  const page = await openPage({ views: { frame: 'tags' } });
  t.after(page.close);
  page.$('[data-seed-list-entry]').value = 'rust';
  page.$('[data-seed-list-op="extend"]').click();
  await page.settle();
  assert.strictEqual(page.last().action, null);
  assert.deepStrictEqual(plain(page.last().list), { field: 'tags', op: 'extend', item: 'rust' });
  assert.strictEqual(page.triggers.length, 1);
  assert.strictEqual(page.triggers[0].event, 'refresh');
});

test('a remove control posts its item\'s index as a list edit, then refreshes', async (t) => {
  const page = await openPage({ views: { frame: 'tags' } });
  t.after(page.close);
  page.d.querySelectorAll('[data-seed-list-op="reduce"]')[1].click();
  await page.settle();
  assert.strictEqual(page.last().action, null);
  assert.deepStrictEqual(plain(page.last().list), { field: 'tags', op: 'reduce', index: 1 });
  assert.strictEqual(page.triggers.length, 1);
});

test('Enter in a list field\'s entry adds its text', async (t) => {
  const page = await openPage({ views: { frame: 'tags' } });
  t.after(page.close);
  const entry = page.$('[data-seed-list-entry]');
  entry.value = 'rust';
  entry.dispatchEvent(new page.w.KeyboardEvent('keydown', { key: 'Enter', bubbles: true }));
  await page.settle();
  assert.deepStrictEqual(plain(page.last().list), { field: 'tags', op: 'extend', item: 'rust' });
});

test('a list edit rejected by the branch is reported, and refreshes nothing', async (t) => {
  const page = await openPage({ views: { frame: 'tags' },
                                reply: body => (body.list ? { error: 'rejected' } : { ok: true }) });
  t.after(page.close);
  page.$('[data-seed-list-op="reduce"]').click();
  await page.settle();
  assert.ok(page.errors.some(e => /rejected/.test(e)));
  assert.strictEqual(page.triggers.length, 0);
});

test('typing in a list field\'s entry sends no draft', async (t) => {
  const page = await openPage({ views: { frame: 'tags' } });
  t.after(page.close);
  const entry = page.$('[data-seed-list-entry]');
  entry.value = 'rust';
  entry.dispatchEvent(new page.w.Event('change', { bubbles: true }));
  await page.settle();
  assert.strictEqual(page.envelopes().length, 0);
});

test('an edit from inside a list field reports its entry as the point, in edit mode', async (t) => {
  const page = await openPage({ views: { frame: 'tags' } });
  t.after(page.close);
  const entry = page.$('[data-seed-list-entry]');
  entry.focus();
  entry.value = 'rust';
  page.$('[data-seed-list-op="extend"]').click();
  await page.settle();
  assert.strictEqual(page.last().focus, '@0/meta/tags/entry');
  assert.deepStrictEqual(plain(page.last().modes), ['field-editing']);
});

// What keyboard navigation builds on (step 8a of SEED-0015).

test('Mousetrap is loaded, and hears keys pressed in the page', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  let heard = 0;
  page.w.Mousetrap.bind('ctrl+up', () => { heard += 1; });
  page.d.body.dispatchEvent(new page.w.KeyboardEvent('keydown',
    { key: 'ArrowUp', keyCode: 38, which: 38, ctrlKey: true, bubbles: true }));
  assert.strictEqual(heard, 1);
});

// A page with the real CodeMirror editor, as the portal builds it.  jsdom
// does no layout, so the measurements CodeMirror makes are stubbed.
function openEditorPage() {
  const dom = new JSDOM('<!DOCTYPE html><body><div id="editor"></div></body>',
                        { runScripts: 'dangerously', pretendToBeVisual: true });
  const w = dom.window, d = w.document;
  const none = () => ({ length: 0, item: () => null, [Symbol.iterator]: function* () {} });
  w.Range.prototype.getClientRects = none;
  w.Range.prototype.getBoundingClientRect = () => ({ left: 0, right: 0, top: 0, bottom: 0, width: 0, height: 0 });
  const s = d.createElement('script'); s.textContent = sources.codemirror; d.head.appendChild(s);
  return { w, d, target: d.getElementById('editor'), close: () => w.close() };
}

// Press KEY in the editor VIEW, as a keydown CodeMirror's keymaps receive.
function press(page, view, key, keyCode) {
  const event = new page.w.KeyboardEvent('keydown', { key, keyCode, bubbles: true, cancelable: true });
  view.contentDOM.dispatchEvent(event);
  return event;
}

test('the editor takes a key first, and Seed\'s binding for it runs only when the editor declines it', (t) => {
  const page = openEditorPage();
  t.after(page.close);
  let left = 0;
  const view = page.w.createCodemirror(page.target, '(a b c)', 'lisp',
    { keys: [{ key: 'Escape', run: () => { left += 1; return true; } }] });
  view.dispatch({ selection: { anchor: 0, head: 3 } });
  press(page, view, 'Escape', 27);
  assert.strictEqual(left, 0, 'the first Escape collapses the selection');
  assert.ok(view.state.selection.main.empty);
  press(page, view, 'Escape', 27);
  assert.strictEqual(left, 1, 'the second Escape reaches Seed');
});

test('a key the editor leaves unbound reaches Seed\'s binding', (t) => {
  const page = openEditorPage();
  t.after(page.close);
  let crossed = 0;
  const view = page.w.createCodemirror(page.target, 'text', 'markdown',
    { keys: [{ key: 'Tab', run: () => { crossed += 1; return true; } }] });
  const event = press(page, view, 'Tab', 9);
  assert.strictEqual(crossed, 1);
  assert.ok(event.defaultPrevented);
});

test('without Seed\'s keys, the editor is as before', (t) => {
  const page = openEditorPage();
  t.after(page.close);
  const view = page.w.createCodemirror(page.target, 'Body', 'markdown');
  assert.strictEqual(view.state.doc.toString(), 'Body');
  assert.strictEqual(press(page, view, 'Escape', 27).defaultPrevented, false);
  assert.strictEqual(press(page, view, 'Tab', 9).defaultPrevented, false);
});

// Keyboard navigation (step 8 of SEED-0015).  In the article form, the
// pane's row holds the form alone, written @0: its children are the
// editing group #0 (title, body), the meta panel (status, update-meta),
// save and back.  With the bank in the header, the row is the bank, @0,
// then the form, @1.

test('each member of a pane\'s row has one tab stop, and every other navigable element is reached from script', async (t) => {
  const page = await openPage({ views: { header: 'bank', frame: 'form' } });
  t.after(page.close);
  const zero = [...page.d.querySelectorAll('[tabindex="0"]')];
  assert.deepStrictEqual(zero.map(e => e.dataset.navKey), ['save', 'title']);
  for (const element of page.d.querySelectorAll('#pane [data-nav]')) {
    assert.ok(element.hasAttribute('tabindex'), `${element.dataset.navKey} is focusable`);
  }
  assert.strictEqual(page.$('input[data-seed-field="title"]').getAttribute('tabindex'), '-1');
  assert.strictEqual(page.$('select[data-seed-field="status"]').getAttribute('tabindex'), '-1');
});

test('Up moves the point to the parent group, and Down to the child last visited, or else the first', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="body"]').focus();
  pressKey(page, 'ArrowUp');
  assert.strictEqual(focusedKey(page), '#0');
  pressKey(page, 'ArrowUp');
  assert.strictEqual(focusedKey(page), 'article');
  pressKey(page, 'ArrowUp');
  assert.strictEqual(focusedKey(page), 'article', 'the row member is the top');
  pressKey(page, 'ArrowDown');
  assert.strictEqual(focusedKey(page), '#0');
  pressKey(page, 'ArrowDown');
  assert.strictEqual(focusedKey(page), 'body', 'the child last visited');
  pressKey(page, 'ArrowDown');
  assert.strictEqual(focusedKey(page), 'body', 'a stop has no children');
  pressKey(page, 'ArrowUp');
  pressKey(page, 'ArrowRight');
  pressKey(page, 'ArrowDown');
  assert.strictEqual(focusedKey(page), 'status', 'a group never visited goes to its first child');
});

test('Right and Left move to the next and previous branch, at the same depth, to the node last visited', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="title"]').focus();
  const keys = moves => moves.map(key => { pressKey(page, key); return focusedKey(page); });
  assert.deepStrictEqual(keys(['ArrowRight', 'ArrowRight', 'ArrowRight', 'ArrowRight']),
                         ['body', 'status', 'update-meta', 'save']);
  assert.deepStrictEqual(keys(['ArrowLeft', 'ArrowLeft', 'ArrowLeft']), ['meta', '#0', '#0'],
                         'from a shallower stop, the same depth');
  assert.deepStrictEqual(keys(['ArrowDown', 'ArrowRight']), ['body', 'update-meta'],
                         'into the branch, to the node last visited');
  assert.deepStrictEqual(keys(['ArrowLeft', 'ArrowLeft', 'ArrowLeft', 'ArrowLeft']),
                         ['status', 'body', 'title', 'title']);
});

test('arrow keys are taken only where the point is: elsewhere they keep the browser\'s meaning', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  assert.strictEqual(pressKey(page, 'ArrowDown', {}, page.d.body).defaultPrevented, false);
  page.$('[data-nav-key="title"]').focus();
  assert.strictEqual(pressKey(page, 'ArrowDown').defaultPrevented, true);
});

test('the point and its group are marked, to show where Left and Right will move', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="title"]').focus();
  pressKey(page, 'ArrowRight');
  assert.deepStrictEqual([...page.d.querySelectorAll('.seed-point')].map(e => e.dataset.navKey), ['body']);
  assert.deepStrictEqual([...page.d.querySelectorAll('.seed-point-group')].map(e => e.dataset.navKey), ['#0']);
  assert.strictEqual(page.$('[data-nav-key="body"]').getAttribute('tabindex'), '0');
  assert.strictEqual(page.$('[data-nav-key="title"]').getAttribute('tabindex'), '-1');
});

test('Enter on a field enters its edit mode, where arrows are the field\'s, and Escape leaves it', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="title"]').focus();
  assert.strictEqual(pressKey(page, 'Enter').defaultPrevented, true);
  assert.strictEqual(page.d.activeElement, page.$('input[data-seed-field="title"]'));
  assert.deepStrictEqual(page.place().modes, ['field-editing']);
  assert.strictEqual(pressKey(page, 'ArrowRight').defaultPrevented, false);
  assert.strictEqual(pressKey(page, 'a').defaultPrevented, false, 'letters are text');
  assert.strictEqual(page.d.activeElement, page.$('input[data-seed-field="title"]'));
  assert.strictEqual(pressKey(page, 'Escape').defaultPrevented, true);
  assert.strictEqual(focusedKey(page), 'title');
  assert.deepStrictEqual(page.place().modes, []);
});

test('a choice is edited as a field is: Enter focuses its select', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="status"]').focus();
  pressKey(page, 'Enter');
  assert.strictEqual(page.d.activeElement, page.$('select[data-seed-field="status"]'));
  pressKey(page, 'Escape');
  assert.strictEqual(focusedKey(page), 'status');
});

test('focusing a field\'s input by pointer enters its edit mode, and focus leaving it leaves the mode', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('input[data-seed-field="title"]').focus();
  assert.strictEqual(page.place().focus, '@0/#0/title');
  assert.deepStrictEqual(page.place().modes, ['field-editing']);
  page.$('button[data-action="back"]').focus();
  assert.strictEqual(page.place().focus, '@0/back');
  assert.deepStrictEqual(page.place().modes, []);
});

test('Enter on a control activates it, once', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="back"]').focus();
  assert.strictEqual(pressKey(page, 'Enter').defaultPrevented, true);
  await page.settle();
  assert.deepStrictEqual(page.envelopes().map(e => e.action), ['back']);
});

test('Enter on a group moves down into it', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="meta"]').focus();
  pressKey(page, 'Enter');
  assert.strictEqual(focusedKey(page), 'status');
});

test('Control with Up and Down move between the pane\'s bank and its work area, returning to the place left', async (t) => {
  const page = await openPage({ views: { header: 'bank', frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="title"]').focus();
  pressKey(page, 'ArrowRight');
  assert.strictEqual(pressKey(page, 'ArrowUp', { ctrlKey: true }).defaultPrevented, true);
  assert.ok(page.$('#header').contains(page.d.activeElement), 'the bank');
  assert.strictEqual(focusedKey(page), 'save');
  pressKey(page, 'ArrowDown', { ctrlKey: true });
  assert.strictEqual(focusedKey(page), 'body', 'the place left in the work area');
  pressKey(page, 'ArrowDown', { ctrlKey: true });
  assert.ok(page.$('#header').contains(page.d.activeElement), 'with one bank, either press reaches it');
});

test('Space and the Menu key announce, in a live region, that nothing is available yet', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="back"]').focus();
  assert.strictEqual(pressKey(page, ' ').defaultPrevented, true);
  const region = page.$('#seed-announce');
  assert.ok(region && region.getAttribute('aria-live') === 'polite');
  assert.match(page.announced(), /available/);
  region.textContent = '';
  assert.strictEqual(pressKey(page, 'ContextMenu').defaultPrevented, true);
  assert.match(page.announced(), /menu/i);
  region.textContent = '';
  assert.strictEqual(pressKey(page, 'F10', { shiftKey: true }).defaultPrevented, true);
  assert.match(page.announced(), /menu/i);
  await page.settle();
  assert.strictEqual(page.envelopes().length, 0, 'nothing is posted');
});

test('Tab is left to the browser', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="title"]').focus();
  assert.strictEqual(pressKey(page, 'Tab').defaultPrevented, false);
});

test('each request reports the pane\'s place: the path to the point, the visited map and the local modes', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="title"]').focus();
  pressKey(page, 'ArrowRight');
  pressKey(page, 'ArrowRight');
  page.$('button[data-action="back"]').click();
  await page.settle();
  assert.strictEqual(page.last().focus, '@0/meta/status');
  assert.deepStrictEqual(plain(page.last().visited), { '@0': 'meta', '@0/#0': 'body', '@0/meta': 'status' });
  assert.deepStrictEqual(plain(page.last().modes), []);
});

test('the place is kept in #main\'s data, and restored after a swap replaces the view', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="status"]').focus();
  assert.strictEqual(page.place().focus, '@0/meta/status');
  await page.swap('frame', 'form');
  assert.strictEqual(focusedKey(page), 'status');
  assert.ok(page.$('#frame').contains(page.d.activeElement), 'the new view\'s element');
  assert.strictEqual(page.d.activeElement.getAttribute('tabindex'), '0');
});

test('a place no longer in the view falls back to the first stop of its row member, not the one last visited', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="body"]').focus();
  page.nav().places['demo.access*cms'].focus = '@0/gone';
  await page.swap('frame', 'form');
  assert.strictEqual(focusedKey(page), 'title');
});

test('after an item is added from the entry in edit mode, the entry is in edit mode again', async (t) => {
  const page = await openPage({ views: { frame: 'tags' } });
  t.after(page.close);
  page.$('[data-nav-key="entry"]').focus();
  pressKey(page, 'Enter');
  const entry = page.$('[data-seed-list-entry]');
  assert.strictEqual(page.d.activeElement, entry);
  entry.value = 'rust';
  pressKey(page, 'Enter');
  await page.settle();
  assert.deepStrictEqual(plain(page.last().list), { field: 'tags', op: 'extend', item: 'rust' });
  assert.strictEqual(page.last().focus, '@0/meta/tags/entry');
  await page.swap('frame', 'tagsAdded');
  assert.ok(page.d.activeElement.hasAttribute('data-seed-list-entry'));
  assert.deepStrictEqual(page.place().modes, ['field-editing']);
  const items = [...page.d.querySelectorAll('[data-seed-item]')].map(i => i.dataset.seedItem);
  assert.deepStrictEqual(items, ['news', 'lisp', 'rust']);
});

test('a page loaded afresh restores the place its view carries, edit mode and draft included', async (t) => {
  const page = await openPage({ views: { frame: 'placed' } });
  t.after(page.close);
  assert.strictEqual(page.d.activeElement, page.$('input[data-seed-field="title"]'));
  assert.strictEqual(page.d.activeElement.value, 'Unsaved');
  assert.deepStrictEqual(page.place().modes, ['field-editing']);
});

test('the client\'s own place outranks the place a swapped view carries', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="back"]').focus();
  await page.swap('frame', 'placed');
  assert.strictEqual(focusedKey(page), 'back');
});

test('the editor takes Seed\'s edit-mode keys: Enter on its stop focuses it, and Escape returns to the stop', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  const stop = page.$('[data-nav-key="body"]');
  stop.focus();
  pressKey(page, 'Enter');
  assert.strictEqual(page.d.activeElement, stop._view.contentDOM);
  assert.deepStrictEqual(page.place().modes, ['field-editing']);
  const escape = stop._view.options.keys.find(k => k.key === 'Escape');
  assert.ok(escape, 'the edit mode\'s Escape is given to the editor');
  assert.strictEqual(escape.run(), true);
  assert.strictEqual(page.d.activeElement, stop);
  assert.deepStrictEqual(page.place().modes, []);
});

test('a request reports only the visited entries of groups present in the pane', async (t) => {
  const page = await openPage({ views: { frame: 'tags' } });
  t.after(page.close);
  page.$('[data-nav-key="item-lisp"]').focus();
  assert.strictEqual(page.place().visited['@0/meta/tags'], 'item-lisp');
  await page.swap('frame', 'form');
  page.$('button[data-action="back"]').click();
  await page.settle();
  assert.ok(!('@0/meta/tags' in page.last().visited), 'the list field is gone');
  assert.strictEqual(page.last().visited['@0/meta'], 'tags', 'the panel is present');
  assert.strictEqual(page.place().visited['@0/meta/tags'], 'item-lisp', 'the client keeps it');
});

test('an editor\'s edit mode, restored after a swap, is entered once the new editor is ready', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="body"]').focus();
  pressKey(page, 'Enter');
  // The swap settles before Alpine has started the new editor: the earliest
  // the restore can find it.
  page.d.getElementById('frame').innerHTML = sources.views.form;
  page.$('#frame').dispatchEvent(new page.w.Event('htmx:afterSettle', { bubbles: true }));
  const stop = page.$('[data-nav-key="body"]');
  assert.strictEqual(page.d.activeElement, stop, 'its stop holds focus while it loads');
  await page.settle();
  assert.ok(stop._view, 'the new editor is ready');
  assert.strictEqual(page.d.activeElement, stop._view.contentDOM);
  assert.deepStrictEqual(page.place().modes, ['field-editing']);
  assert.strictEqual(stop._view.contentDOM.getAttribute('tabindex'), '-1', 'out of the tab order');
});

test('a press already handled, as by an editor\'s own keymap, is not taken again', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('[data-nav-key="title"]').focus();
  page.d.addEventListener('keydown', event => event.preventDefault(), true);
  pressKey(page, 'ArrowRight');
  assert.strictEqual(focusedKey(page), 'title');
});

test('a key holding a slash or a percent sign is escaped in a path, and the point restored by it', async (t) => {
  const page = await openPage({ views: { frame: 'slashed' } });
  t.after(page.close);
  page.$('[data-nav-key="AC/DC"]').focus();
  assert.strictEqual(page.place().focus, '@0/AC%2FDC');
  pressKey(page, 'ArrowRight');
  assert.strictEqual(focusedKey(page), '100%');
  assert.strictEqual(page.place().focus, '@0/100%25');
  assert.strictEqual(page.place().visited['@0'], '100%', 'a visited entry names the child by its key');
  await page.swap('frame', 'slashed');
  assert.strictEqual(focusedKey(page), '100%');
  page.$('[data-nav-key="AC/DC"]').focus();
  await page.swap('frame', 'slashed');
  assert.strictEqual(focusedKey(page), 'AC/DC');
});

test('Enter on a link follows it, by the anchor\'s own click, and posts nothing', async (t) => {
  const page = await openPage({ views: { frame: 'linked' } });
  t.after(page.close);
  const link = page.$('a[data-nav-key="public"]');
  const clicks = [];
  // jsdom does not navigate; the click's default is what follows the link.
  link.addEventListener('click', event => { clicks.push(event.defaultPrevented); event.preventDefault(); });
  link.focus();
  assert.strictEqual(focusedKey(page), 'public');
  assert.strictEqual(pressKey(page, 'Enter').defaultPrevented, true);
  await page.settle();
  assert.deepStrictEqual(clicks, [false], 'one click, its default left to the browser');
  assert.strictEqual(page.envelopes().length, 0);
  pressKey(page, 'ArrowRight');
  assert.strictEqual(focusedKey(page), 'back');
});

// Sorting by keyboard (SEED-0022, step 2).

const carried = page => [...page.d.querySelectorAll('.seed-carried')].map(e => e.dataset.navKey);
const cursor = page => {
  const before = page.$('.seed-drop-before'), after = page.$('.seed-drop-after');
  return before ? 'before ' + before.dataset.navKey : after ? 'after ' + after.dataset.navKey : null;
};
const pickUp = (page, key) => { page.$(`[data-nav-key="${key}"]`).focus(); return pressKey(page, ' '); };

test('Space on a sortable item picks it up: highlighted, the cursor in its place, and announced', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' } });
  t.after(page.close);
  assert.strictEqual(pickUp(page, 'hammer').defaultPrevented, true);
  assert.deepStrictEqual(page.place().modes, ['carrying']);
  assert.deepStrictEqual(carried(page), ['hammer']);
  assert.strictEqual(cursor(page), 'before hammer');
  assert.strictEqual(page.announced(), 'Picked up Hammer, 1 of 3.');
});

test('Left and Right move the cursor between gaps, as they move the point among siblings, skipping the gap that changes nothing', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' } });
  t.after(page.close);
  pickUp(page, 'hammer');
  pressKey(page, 'ArrowRight');
  assert.strictEqual(cursor(page), 'before wrench');
  assert.strictEqual(page.announced(), 'Before Wrench.');
  pressKey(page, 'ArrowRight');
  assert.strictEqual(cursor(page), 'after wrench');
  assert.strictEqual(page.announced(), 'At the end.');
  pressKey(page, 'ArrowRight');
  assert.strictEqual(cursor(page), 'after wrench', 'the end is the last gap');
  pressKey(page, 'ArrowLeft');
  pressKey(page, 'ArrowLeft');
  assert.strictEqual(cursor(page), 'before hammer');
  assert.strictEqual(page.announced(), 'In its place.');
  assert.strictEqual(focusedKey(page), 'hammer', 'the point stays on the item');
});

test('Up and Down, kept for moves between levels, are taken while an item is carried, and do nothing', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' } });
  t.after(page.close);
  pickUp(page, 'hammer');
  pressKey(page, 'ArrowRight');
  assert.strictEqual(pressKey(page, 'ArrowDown').defaultPrevented, true);
  assert.strictEqual(pressKey(page, 'ArrowUp').defaultPrevented, true);
  assert.strictEqual(cursor(page), 'before wrench');
  assert.deepStrictEqual(page.place().modes, ['carrying']);
  assert.strictEqual(focusedKey(page), 'hammer');
});

test('the layout does not change the keys: in a horizontal sequence too, Left and Right seek, and Up and Down do nothing', async (t) => {
  const page = await openPage({ views: { frame: 'sortableRow' } });
  t.after(page.close);
  pickUp(page, 'hammer');
  pressKey(page, 'ArrowDown');
  assert.strictEqual(cursor(page), 'before hammer');
  pressKey(page, 'ArrowRight');
  assert.strictEqual(cursor(page), 'before wrench');
  pressKey(page, 'ArrowLeft');
  assert.strictEqual(cursor(page), 'before hammer');
});

test('Enter places the item: one move, the mode left, announced, and the view refreshed', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' } });
  t.after(page.close);
  pickUp(page, 'hammer');
  pressKey(page, 'ArrowRight');
  pressKey(page, 'ArrowRight');
  assert.strictEqual(pressKey(page, 'Enter').defaultPrevented, true);
  await page.settle();
  const moves = page.envelopes();
  assert.strictEqual(moves.length, 1);
  assert.deepStrictEqual({ action: moves[0].action, args: moves[0].args, modes: moves[0].modes },
                         { action: 'reposition', args: { sequence: 'tools', item: 'hammer', before: null }, modes: [] });
  assert.deepStrictEqual(page.place().modes, []);
  assert.deepStrictEqual(carried(page), []);
  assert.strictEqual(cursor(page), null);
  assert.strictEqual(page.announced(), 'Placed.');
  assert.ok(page.triggers.length > 0, 'the view is refreshed');
  assert.strictEqual(page.place().focus, '@0/tools/hammer', 'the place is the moved item');
});

test('Space places too, before the item at the cursor', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' } });
  t.after(page.close);
  pickUp(page, 'wrench');
  pressKey(page, 'ArrowLeft');
  assert.strictEqual(cursor(page), 'before screwdriver');
  pressKey(page, ' ');
  await page.settle();
  assert.deepStrictEqual(page.last().args, { sequence: 'tools', item: 'wrench', before: 'screwdriver' });
});

test('placing an item where it was sends nothing, and puts it back', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' } });
  t.after(page.close);
  pickUp(page, 'screwdriver');
  pressKey(page, 'Enter');
  await page.settle();
  assert.strictEqual(page.envelopes().length, 0);
  assert.strictEqual(page.announced(), 'Put back.');
  assert.deepStrictEqual(page.place().modes, []);
});

test('Escape puts the item back: nothing sent, the marks gone, the point on the item', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' } });
  t.after(page.close);
  pickUp(page, 'hammer');
  pressKey(page, 'ArrowRight');
  assert.strictEqual(pressKey(page, 'Escape').defaultPrevented, true);
  await page.settle();
  assert.strictEqual(page.envelopes().length, 0);
  assert.deepStrictEqual(carried(page), []);
  assert.strictEqual(cursor(page), null);
  assert.deepStrictEqual(page.place().modes, []);
  assert.strictEqual(focusedKey(page), 'hammer');
  assert.strictEqual(page.announced(), 'Put back.');
});

test('in a list field, a category is picked up by its value, and its move is a list edit', async (t) => {
  const page = await openPage({ views: { frame: 'sortableTags' } });
  t.after(page.close);
  pickUp(page, 'item-news');
  assert.strictEqual(page.announced(), 'Picked up news, 1 of 3.');
  pressKey(page, 'ArrowRight');
  assert.strictEqual(page.announced(), 'Before code.');
  pressKey(page, 'Enter');
  await page.settle();
  assert.deepStrictEqual({ action: page.last().action, list: page.last().list },
                         { action: null, list: { field: 'tags', op: 'reposition', item: 'news', before: 'code' } });
});

test('carrying is not reported: a request sent while an item is carried names no such mode', async (t) => {
  const page = await openPage({ views: { frame: 'sortableTags' } });
  t.after(page.close);
  pickUp(page, 'item-news');
  const title = page.$('input[data-seed-field="title"]');
  title.value = 'Changed';
  title.dispatchEvent(new page.w.Event('change', { bubbles: true }));
  await page.settle();
  assert.deepStrictEqual(page.place().modes, ['carrying']);
  assert.deepStrictEqual(page.last().modes, []);
});

test('a refresh ends carrying, and says so', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' } });
  t.after(page.close);
  pickUp(page, 'hammer');
  await page.swap('frame', 'sortable');
  assert.deepStrictEqual(page.place().modes, []);
  assert.match(page.announced(), /put back/);
});

test('focus moved off the carried item puts it back', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' } });
  t.after(page.close);
  pickUp(page, 'hammer');
  page.$('[data-nav-key="back"]').focus();
  assert.deepStrictEqual(page.place().modes, []);
  assert.deepStrictEqual(carried(page), []);
  assert.strictEqual(page.announced(), 'Put back.');
});

test('a move the server rejects is reported, refreshes nothing, and leaves the point where it was', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, reply: () => ({ error: 'Not moved' }) });
  t.after(page.close);
  pickUp(page, 'hammer');
  pressKey(page, 'ArrowRight');
  pressKey(page, 'Enter');
  await page.settle();
  assert.ok(page.errors.some(e => /Not moved/.test(e)));
  assert.strictEqual(page.triggers.length, 0);
  assert.strictEqual(page.place().focus, '@0/tools/hammer');
  assert.strictEqual(focusedKey(page), 'hammer');
  pickUp(page, 'hammer');
  assert.deepStrictEqual(page.place().modes, ['carrying'], 'an item can be picked up again');
});

test('no item is picked up while the last move awaits its refresh', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, hold: true });
  t.after(page.close);
  pickUp(page, 'hammer');
  pressKey(page, 'ArrowRight');
  pressKey(page, 'Enter');
  pickUp(page, 'wrench');
  assert.deepStrictEqual(page.place().modes, []);
  assert.strictEqual(page.announced(), 'The last move is not finished yet.');
  page.release();
  await page.settle();
  await page.swap('frame', 'sortable');
  pickUp(page, 'wrench');
  assert.deepStrictEqual(page.place().modes, ['carrying']);
});

test('Space at anything but a sortable item still announces that nothing else is available', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' } });
  t.after(page.close);
  page.$('[data-nav-key="back"]').focus();
  pressKey(page, ' ');
  assert.strictEqual(page.announced(), 'Nothing else is available here yet.');
  assert.deepStrictEqual(page.place().modes, []);
});

// Sorting by pointer (SEED-0022, step 3): one handler binds Pragmatic to
// every sortable sequence; a drop sends the move the keyboard's place does.

const live = list => list.filter(args => !args.released);
const bindingOf = (list, page, key) => live(list).find(args => args.element === page.$(`[data-nav-key="${key}"]`));

// Drag the item KEY over the item OVER, at its EDGE, and drop it there, as
// Pragmatic calls the bindings' callbacks.
function dragAndDrop(page, key, over, edge, { drop = true } = {}) {
  const source = bindingOf(page.draggables, page, key);
  const payload = { source: { element: source.element, data: source.getInitialData() } };
  source.onDragStart && source.onDragStart(payload);
  const target = bindingOf(page.targets, page, over);
  const self = { element: target.element,
                 data: target.getData({ input: { edge }, element: target.element, source: payload.source }) };
  const canDrop = target.canDrop(payload);
  if (canDrop) {
    target.onDragEnter && target.onDragEnter({ ...payload, self });
    target.onDrag && target.onDrag({ ...payload, self });
  }
  if (drop) {
    if (canDrop) target.onDrop({ ...payload, self });
    source.onDrop && source.onDrop(payload);
  }
  return { source, target, self, canDrop };
}

test('every item of a sortable sequence is bound once, draggable from its handle and a drop target along its axis', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true });
  t.after(page.close);
  const items = ['hammer', 'screwdriver', 'wrench'].map(key => page.$(`[data-nav-key="${key}"]`));
  assert.deepStrictEqual(live(page.draggables).map(args => args.element), items);
  assert.deepStrictEqual(live(page.draggables).map(args => args.dragHandle), items.map(item => item.querySelector('.mfn-drag-handle')));
  assert.deepStrictEqual(live(page.targets).map(args => args.element), items);
  const { self } = dragAndDrop(page, 'hammer', 'wrench', 'bottom', { drop: false });
  assert.deepStrictEqual(plain(self.data.allowedEdges), ['top', 'bottom']);
});

test('a horizontal sequence\'s items are drop targets at their left and right edges', async (t) => {
  const page = await openPage({ views: { frame: 'sortableRow' }, pragmatic: true });
  t.after(page.close);
  const { self } = dragAndDrop(page, 'hammer', 'wrench', 'right', { drop: false });
  assert.deepStrictEqual(plain(self.data.allowedEdges), ['left', 'right']);
});

test('the bindings of a view that is replaced are released, and the new view\'s made', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true });
  t.after(page.close);
  const first = [...page.draggables, ...page.targets];
  await page.swap('frame', 'sortable');
  assert.ok(first.every(args => args.released), 'the old bindings are released');
  assert.strictEqual(live(page.draggables).length, 3);
  assert.strictEqual(live(page.targets).length, 3);
});

test('dragging an item highlights it, and the cursor follows the edge it is over', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true });
  t.after(page.close);
  dragAndDrop(page, 'hammer', 'wrench', 'bottom', { drop: false });
  assert.deepStrictEqual(carried(page), ['hammer']);
  assert.strictEqual(cursor(page), 'after wrench');
  dragAndDrop(page, 'hammer', 'screwdriver', 'bottom', { drop: false });
  assert.strictEqual(cursor(page), 'before wrench');
});

test('a drop sends the move the keyboard\'s place does, and clears the marks', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true });
  t.after(page.close);
  dragAndDrop(page, 'hammer', 'wrench', 'bottom');
  await page.settle();
  assert.deepStrictEqual({ action: page.last().action, args: page.last().args },
                         { action: 'reposition', args: { sequence: 'tools', item: 'hammer', before: null } });
  assert.deepStrictEqual(carried(page), []);
  assert.strictEqual(cursor(page), null);
  assert.ok(page.triggers.length > 0, 'the view is refreshed');
});

test('a drop at an item\'s leading edge places the item before it', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true });
  t.after(page.close);
  dragAndDrop(page, 'wrench', 'screwdriver', 'top');
  await page.settle();
  assert.deepStrictEqual(page.last().args, { sequence: 'tools', item: 'wrench', before: 'screwdriver' });
});

test('a drop that leaves the item where it is sends nothing', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true });
  t.after(page.close);
  dragAndDrop(page, 'hammer', 'hammer', 'bottom');
  dragAndDrop(page, 'hammer', 'screwdriver', 'top');
  await page.settle();
  assert.strictEqual(page.envelopes().length, 0);
  assert.deepStrictEqual(carried(page), []);
});

test('an item is dropped only within its own sequence', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true });
  t.after(page.close);
  const target = bindingOf(page.targets, page, 'wrench');
  assert.strictEqual(target.canDrop({ source: { element: page.$('[data-nav-key="back"]'), data: {} } }), false);
  assert.strictEqual(target.canDrop({ source: { element: page.$('[data-nav-key="hammer"]'),
                                                data: bindingOf(page.draggables, page, 'hammer').getInitialData() } }), true);
});

test('in a list field, a dropped category\'s move is a list edit', async (t) => {
  const page = await openPage({ views: { frame: 'sortableTags' }, pragmatic: true });
  t.after(page.close);
  dragAndDrop(page, 'item-news', 'item-code', 'bottom');
  await page.settle();
  assert.deepStrictEqual({ action: page.last().action, list: page.last().list },
                         { action: null, list: { field: 'tags', op: 'reposition', item: 'news', before: null } });
});

test('the point follows an item dragged from elsewhere once its move is accepted', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true });
  t.after(page.close);
  page.$('[data-nav-key="back"]').focus();
  dragAndDrop(page, 'hammer', 'wrench', 'bottom');
  await page.settle();
  assert.strictEqual(page.place().focus, '@0/tools/hammer');
});

test('the point stays where it was when a dragged item\'s move is rejected', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true, reply: () => ({ error: 'Not moved' }) });
  t.after(page.close);
  page.$('[data-nav-key="back"]').focus();
  dragAndDrop(page, 'hammer', 'wrench', 'bottom');
  await page.settle();
  assert.strictEqual(page.place().focus, '@0/back');
  assert.strictEqual(page.triggers.length, 0);
});

test('no item is dragged while the last move awaits its refresh', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true, hold: true });
  t.after(page.close);
  dragAndDrop(page, 'hammer', 'wrench', 'bottom');
  assert.strictEqual(bindingOf(page.draggables, page, 'wrench').canDrag(), false);
  page.release();
  await page.settle();
  await page.swap('frame', 'sortable');
  assert.strictEqual(bindingOf(page.draggables, page, 'wrench').canDrag(), true);
});

test('dragging an item puts back one carried by keyboard', async (t) => {
  const page = await openPage({ views: { frame: 'sortable' }, pragmatic: true });
  t.after(page.close);
  pickUp(page, 'wrench');
  dragAndDrop(page, 'hammer', 'wrench', 'bottom', { drop: false });
  assert.deepStrictEqual(page.place().modes, []);
  assert.deepStrictEqual(carried(page), ['hammer']);
});

