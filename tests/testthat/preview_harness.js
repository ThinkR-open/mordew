// Runs the script of a page of inst/preview/ in a fake browser:
// node preview_harness.js <script> <input.json>
// The input holds the port of the page, the responses of the server by
// method, and the steps to run, one event loop turn apart.
const fs = require('fs');
const input = JSON.parse(fs.readFileSync(process.argv[3], 'utf8'));
const clone = (value) => JSON.parse(JSON.stringify(value));
const posted = [], fetched = [], opened = [], frames = [], elements = {};
let listener;

function element(tag) {
  const made = {
    tag: tag,
    children: [],
    style: {},
    listeners: {},
    textContent: '',
    get value() {
      if (this.set !== undefined) {
        return this.set;
      }
      return this.children.length > 0 ? this.children[0].textContent : '';
    },
    set value(value) {
      this.set = value;
    },
    appendChild(child) {
      this.children.push(child);
      child.parent = this;
    },
    addEventListener(type, heard) {
      this.listeners[type] = heard;
    },
    setAttribute(name, value) {
      this[name] = value;
    },
    remove() {
      this.parent.children.splice(this.parent.children.indexOf(this), 1);
      this.parent = null;
    }
  };
  if (tag === 'iframe') {
    made.clientWidth = 600;
    made.contentWindow = {
      postMessage: (message, origin) => posted.push({to: 'frame', origin: origin, message: clone(message)})
    };
    frames.push(made);
  }
  return made;
}

global.window = {
  parent: {
    postMessage: (message, origin) => posted.push({to: 'parent', origin: origin, message: clone(message)})
  },
  addEventListener: (type, heard) => { listener = heard; },
  open: (url, target, features) => opened.push([url, target, features])
};
global.document = {
  documentElement: element('html'),
  body: element('body'),
  createElement: element,
  getElementById: (id) => elements[id] || (elements[id] = element(id))
};
global.location = {protocol: 'http:', hostname: '127.0.0.1', port: input.port};
Object.defineProperty(globalThis, 'navigator', {value: {language: 'fr-FR'}, configurable: true});
global.fetch = (url, options) => {
  const request = JSON.parse(options.body);
  fetched.push({url: url, method: options.method, headers: options.headers, body: request});
  const responses = input.responses[request.method];
  if (!responses) {
    return Promise.reject(new Error('Failed to fetch'));
  }
  const response = responses.length > 1 ? responses.shift() : responses[0];
  return Promise.resolve({json: () => Promise.resolve(clone(response))});
};
document.getElementById('theme').value = 'light';

const frame = () => frames[frames.length - 1];
const hear = (source, origin, data) => listener({source: source, origin: origin, data: data});
const fire = (id, type, value) => {
  if (value !== undefined) {
    elements[id].value = value;
  }
  elements[id].listeners[type]({preventDefault() {}});
};

eval(fs.readFileSync(process.argv[2], 'utf8'));

(async () => {
  const turn = () => new Promise((resolve) => setTimeout(resolve, 0));
  await turn();
  for (const step of input.steps) {
    eval(step);
    await turn();
  }
  const text = (id) => elements[id] ? elements[id].textContent : '';
  const entries = elements.log ? elements.log.children : [];
  const state = {
    posted: posted,
    fetched: fetched,
    opened: opened,
    log: entries.map((entry) => entry.children[0].children[0].textContent),
    details: entries.map((entry) => entry.children[0].children[1].textContent),
    note: text('note'),
    description: text('description'),
    schema: text('schema'),
    arguments: elements.arguments ? elements.arguments.value : '',
    options: (elements.tool ? elements.tool.children : []).map((option) => option.textContent),
    scheme: document.documentElement.style.colorScheme || '',
    frames: frames.map((made) => ({
      src: made.src || '',
      sandbox: made.sandbox || '',
      allow: made.allow || '',
      srcdoc: made.srcdoc || '',
      className: made.className || '',
      height: made.style.height || '',
      shown: Boolean(made.parent)
    }))
  };
  process.stdout.write(JSON.stringify(state), () => process.exit(0));
})();
