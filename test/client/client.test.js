// test/client/client.test.js
//
// Tests of Seed's browser client (int.js), the client side of SEED-0015's
// control protocol: gathering collections, sending drafts, the request
// queue, self-submitting fields, focus, the editor component and list
// edits.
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

function readOrExplain(file, how) {
  try { return fs.readFileSync(file, 'utf8'); }
  catch (e) { throw new Error(`${file} is missing; ${how}`); }
}

const GENERATED = 'generate it with (asdf:test-system :seed.client.test)';
const sources = {
  views: JSON.parse(readOrExplain(path.join(FIXTURES, 'views.json'), GENERATED)),
  client: readOrExplain(path.join(FIXTURES, 'int.js'), GENERATED),
  htmx: readOrExplain(path.join(STATIC, 'htmx.min.js'), 'the portal\'s static files are needed'),
  alpine: readOrExplain(path.join(STATIC, 'alpine.js'), 'the portal\'s static files are needed'),
};

const tick = (ms = 0) => new Promise(resolve => setTimeout(resolve, ms));

// Open a page.  VIEWS maps the ids of the page's containers — header and
// frame inside the CMS pane, which declares the branch as the old panes do,
// and other outside it — to the names of rendered views.  REPLY gives the
// reply to an envelope; HOLD delays every reply until release() is called.
async function openPage({ views = {}, reply, hold = false } = {}) {
  // htmx's start-up uses XPath, which jsdom lacks; that one error is
  // expected, and any other is reported.
  const virtualConsole = new VirtualConsole();
  virtualConsole.on('jsdomError', error => {
    if (!/XPath/.test(error.message)) console.error(error);
  });
  const dom = new JSDOM(`<!DOCTYPE html><body>
    <div id="main">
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

  const run = code => { const s = d.createElement('script'); s.textContent = code; d.head.appendChild(s); };
  run('var __PS_MV_REG; window.seedData = {};');
  run(sources.htmx);
  run(sources.alpine);
  await tick();                            // Alpine starts here, before the client loads
  run(`window.createCodemirror = function (target, text, mode) {
         var view = { text: text, mode: mode,
                      state: { doc: { toString: function () { return view.text; } } } };
         target._view = view; return view; };`);
  run(sources.client);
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

  for (const [id, view] of Object.entries(views)) {
    d.getElementById(id).innerHTML = sources.views[view];
  }
  await page.settle();
  return page;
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

test('the field the server holds the focus on is focused after a swap, rendered from its draft', async (t) => {
  const page = await openPage({ views: { frame: 'focused' } });
  t.after(page.close);
  page.d.body.dispatchEvent(new page.w.Event('htmx:afterSettle', { bubbles: true }));
  assert.strictEqual(page.d.activeElement.dataset.seedField, 'title');
  assert.strictEqual(page.d.activeElement.value, 'Unsaved');
});

test('every request reports the field holding the focus', async (t) => {
  const page = await openPage({ views: { frame: 'form' } });
  t.after(page.close);
  page.$('input[data-seed-field="title"]').focus();
  page.$('button[data-action="back"]').click();
  await page.settle();
  assert.strictEqual(page.last().focus, 'title');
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

test('a list field the server holds the focus on has its entry focused after a swap', async (t) => {
  const page = await openPage({ views: { frame: 'focusedTags' } });
  t.after(page.close);
  page.d.body.dispatchEvent(new page.w.Event('htmx:afterSettle', { bubbles: true }));
  assert.ok(page.d.activeElement.hasAttribute('data-seed-list-entry'));
  const items = [...page.d.querySelectorAll('[data-seed-item]')].map(i => i.dataset.seedItem);
  assert.deepStrictEqual(items, ['news', 'lisp', 'rust']);
});

test('an edit from inside a list field reports the list field as the focus', async (t) => {
  const page = await openPage({ views: { frame: 'tags' } });
  t.after(page.close);
  const entry = page.$('[data-seed-list-entry]');
  entry.focus();
  entry.value = 'rust';
  page.$('[data-seed-list-op="extend"]').click();
  await page.settle();
  assert.strictEqual(page.last().focus, 'tags');
});
