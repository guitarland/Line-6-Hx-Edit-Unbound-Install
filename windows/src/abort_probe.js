'use strict';

function installAbortProbe(tracePath) {
  try {
    if (Process.arch !== 'ia32') throw new Error('Unsupported architecture');
    const target = Process.mainModule.base.add(0x62ebf4);
    const bytes = Array.from(new Uint8Array(target.readByteArray(11)), byte => byte.toString(16).padStart(2, '0')).join('');
    if (bytes !== 'e86101010085c074086a16') throw new Error('HX Edit abort guard mismatch');
    const describe = address => {
      const module = Process.findModuleByAddress(address);
      return module ? {module: module.name, offset: address.sub(module.base).toString()} : {module: 'unknown'};
    };
    const hook = Interceptor.attach(target, {
      onEnter() {
        try {
          let frames = [];
          try { frames = Thread.backtrace(this.context, Backtracer.ACCURATE).slice(0, 24).map(describe); }
          catch (_) { }
          const event = {time: new Date().toISOString(), type: 'abortProbe', stage: 'abort',
                         caller: describe(this.returnAddress), frames};
          try {
            const file = new File(tracePath, 'a');
            try { file.write(JSON.stringify(event) + '\n'); file.flush(); } finally { file.close(); }
          } catch (_) { }
          send(event);
        } catch (_) { }
      },
    });
    send({type: 'abortProbe', stage: 'installed'});
    return hook;
  } catch (error) {
    send({type: 'abortProbe', stage: 'unavailable', error: String(error.message)});
    return null;
  }
}