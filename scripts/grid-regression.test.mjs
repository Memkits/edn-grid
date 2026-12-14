import assert from 'node:assert/strict';
import nodeTest from 'node:test';
import * as rt from '../js-out/$runtime.mjs';
import * as c from '../js-out/calcit.core.mjs';
import { comp_home, comp_container } from '../js-out/app.comp.container.mjs';
import { comp_list, comp_map, comp_vector, comp_data } from '../js-out/app.comp.edn-grid.mjs';
import { store } from '../js-out/app.schema.mjs';
import { updater } from '../js-out/app.updater.mjs';
import { as_element, child_pair_value, component_$q_, component_tree, element_children, element_event } from '../js-out/respo.util.detect.mjs';
import { make_string } from '../js-out/respo.render.html.mjs';
import { event__GT_edn } from '../js-out/respo.util.format.mjs';
import { with_memo_frame } from '../js-out/respo.memo.mjs';
import { new_reel } from '../js-out/reel.typed.mjs';

const test = (name, run) => nodeTest(name, () => with_memo_frame(run));

const t = c.init_tags(['event', 'children', 'click', 'input', 'some', 'value', 'content', 'data', 'error', 'page', 'grid', 'states', 'cursor', 'root', 'a', 'node', 'store', 'base', 'ok', 'list', 'map', 'number', 'string', 'bool', 'nil', 'tag']);
const map = c._$n__$M_;
const some = (value) => c._PCT__$o__$o_(c.Option, t.some, value);
const noError = c._PCT__$o__$o_(c.Option, c.newTag('none'));
const unwrap = (opt) => rt.$optionUnwrap(opt);
const field = (v, k) => unwrap(c.get(v, k));
const nth = (v, i) => unwrap(rt.$nth(v, i));
const en = c._$n_enum_$o_nth;
const edn = (src) => {
  const op = dispatch(handler(comp_home(src, noError), t.click, 'Parse EDN'));
  assert.equal(en(op, 0), t.data, `failed to parse EDN: ${src}`);
  return en(op, 1);
};
const ednNum = (n) => c._PCT__$o__$o_(c.EdnValue, t.number, n);
const ednStr = (s) => c._PCT__$o__$o_(c.EdnValue, t.string, s);
const ednTag = (name) => c._PCT__$o__$o_(c.EdnValue, t.tag, name);

function handler(node, kind, label = '') {
  if (component_$q_(node)) return handler(unwrap(component_tree(node)), kind, label);
  const element = as_element(node);
  if (!label || make_string(node).includes(label)) {
    const fn = c.get(element_event(element), kind);
    if (en(fn, 0) === t.some) return unwrap(fn);
  }
  const children = element_children(element);
  for (let i = 0; i < c.count(children); i++) {
    const pair = nth(children, i);
    if (en(pair.node, 0) !== t.some) continue;
    const found = handler(child_pair_value(pair), kind, label);
    if (found) return found;
  }
}
function dispatch(fn, event = event__GT_edn(new Event('click'))) {
  assert.equal(typeof fn, 'function');
  const ops = [];
  fn(event, (...args) => { assert.equal(args.length, 1); ops.push(args[0]); });
  assert.equal(ops.length, 1);
  return ops[0];
}

for (const [label, text] of [['Parse JSON', '{"a":[1,2]}'], ['Parse EDN', '{} (:a ([] 1 2))']]) {
  test(`${label} keeps parsed data and switches to grid page`, () => {
    const op = dispatch(handler(comp_home(text, noError), t.click, label));
    const next = updater(store, op, 'parse', 1);
    assert.equal(en(op, 0), t.data);
    assert.equal(field(next, t.page), t.grid);
    assert.ok(c._$e_(field(next, t.error), noError));
    const parsed = unwrap(field(next, t.data));
    assert.equal(en(parsed, 0), t.map);
  });
}

test('invalid JSON dispatches an error without replacing previous data', () => {
  const kept = ednStr('kept');
  const initial = rt.$assoc(store, t.data, some(kept));
  const op = dispatch(handler(comp_home('{broken', noError), t.click, 'Parse JSON'));
  assert.equal(en(op, 0), t.error);
  const next = updater(initial, op, 'error', 1);
  assert.ok(c._$e_(unwrap(field(next, t.data)), kept));
  assert.ok(unwrap(field(next, t.error)).length > 0);
});

test('text input sends a single content Enum', () => {
  const native = new Event('input');
  Object.defineProperty(native, 'target', { value: { value: 'fixture' } });
  const op = dispatch(handler(comp_home('', noError), t.input), event__GT_edn(native));
  assert.equal(field(updater(store, op, 'input', 1), t.content), 'fixture');
});

for (const [name, render, data] of [
  ['list', comp_list, c._$L_(ednNum(1), ednNum(2))],
  ['vector', comp_vector, c._$L_(ednNum(1), ednNum(2))],
  ['map', comp_map, map(ednTag('a'), ednNum(1))],
]) {
  test(`${name} fold/unfold preserves top-level store and nested cursor`, () => {
    const cursor = c._$L_(t.root);
    let states = map(t.cursor, cursor);
    const op = dispatch(handler(render(states, data), t.click));
    assert.equal(en(op, 0), t.states);
    assert.ok(c._$e_(en(op, 1), cursor));
    assert.equal(en(op, 2), true);
    let next = updater(store, op, 'fold', 1);
    assert.equal(field(field(field(next, t.states), t.root), t.data), true);
    assert.equal(field(next, t.page), field(store, t.page));
    assert.equal(rt.$contains(field(next, t.states), t.states), false);
    states = rt.$assoc(field(field(next, t.states), t.root), t.cursor, cursor);
    assert.ok(make_string(render(states, data)).includes('folded'));
    const unfold = dispatch(handler(render(states, data), t.click, 'folded'));
    next = updater(next, unfold, 'unfold', 2);
    assert.equal(field(field(field(next, t.states), t.root), t.data), false);
  });
}

test('nested collections and scalar values render without runtime Option errors', () => {
  const data = edn('{} (:a ([] |fixture-value 42 true nil ({} (:a |nested))))');
  const html = make_string(comp_data(map(t.cursor, c._$L_()), data));
  for (const value of ['fixture-value', '42', 'true', 'nil', 'nested']) assert.ok(html.includes(value));
});

test('mixed numeric, string and Tag state branches survive full grid rendering', () => {
  const states = map(0, map(t.data, true), 'value-branch', map(t.data, false), t.root, map(t.data, false));
  const data = edn('{} (:a ([] |mixed-state))');
  const next = rt.$assoc(rt.$assoc(rt.$assoc(store, t.states, states), t.data, some(data)), t.page, t.grid);
  const html = make_string(comp_container(new_reel(next), () => {}));
  assert.ok(html.includes('mixed-state'));
  assert.equal(field(field(states, 0), t.data), true);
  assert.equal(field(field(states, 'value-branch'), t.data), false);
});

test('a collection used as an EDN map key can contain nested foldable values', () => {
  const data = edn('{} (([] |nested-key 42) ({} (:a |nested-value)))');
  const html = make_string(comp_data(map(t.cursor, c._$L_()), data));
  assert.ok(html.includes('nested-key'));
  assert.ok(html.includes('nested-value'));
  const key = c._$L_('nested-key', 42);
  const cursor = c._$L_(t.root, key);
  const innerMap = map(ednTag('a'), ednStr('nested-value'));
  const op = dispatch(handler(comp_map(map(t.cursor, cursor), innerMap), t.click));
  const next = updater(store, op, 'fold-collection-key', 1);
  assert.equal(field(field(field(field(next, t.states), t.root), key), t.data), true);
});
