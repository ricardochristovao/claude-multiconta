// osascript -l JavaScript chats.js list <profile>
// osascript -l JavaScript chats.js copy <source-profile> <target-profile> [--apply] <id>...
// Copies Code tab conversations with their history and files. Never changes or deletes the source.
ObjC.import('Foundation');
const fm = $.NSFileManager.defaultManager;
const ls = p => (ObjC.deepUnwrap(fm.contentsOfDirectoryAtPathError(p, null)) || []);
const isDir = p => { const r = Ref(); return fm.fileExistsAtPathIsDirectory(p, r) && !!r[0]; };
const read = p => JSON.parse(ObjC.unwrap($.NSString.stringWithContentsOfFileEncodingError(p, 4, null)));
const UUID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/;
function account(profile) {
  const root = profile + '/claude-code-sessions', found = [];
  ls(root).filter(x => UUID.test(x)).forEach(o => ls(root + '/' + o).filter(x => UUID.test(x)).forEach(u => {
    const d = root + '/' + o + '/' + u; if (isDir(d)) found.push(d);
  }));
  if (!found.length) throw new Error('No signed-in account in: ' + profile);
  if (found.length > 1) throw new Error('More than one account in this profile; copy manually:\n' + found.join('\n'));
  return found[0];
}
const write = (p, text) => {
  if (!fm.createFileAtPathContentsAttributes(p, $(text).dataUsingEncoding(4), $({ NSFilePosixPermissions: 0o600 }))) throw new Error('Could not write: ' + p);
};
const sh = Application.currentApplication(); sh.includeStandardAdditions = true;
const q = s => "'" + s.replace(/'/g, "'\\''") + "'";
// APFS clones: instant, and no extra disk space until a file changes.
const copyDir = (from, to) => sh.doShellScript(`mkdir -p ${q(to.replace(/\/[^/]*$/, ''))} && { ditto --clone ${q(from)} ${q(to)} 2>/dev/null || ditto ${q(from)} ${q(to)}; }`);
const env = k => { const v = $.NSProcessInfo.processInfo.environment.objectForKey(k); return v.isNil() ? '' : ObjC.unwrap(v); };
const projects = (env('CLAUDE_CONFIG_DIR') || env('HOME') + '/.claude') + '/projects';
const projectDir = cwd => projects + '/' + cwd.normalize('NFC').replace(/[^a-zA-Z0-9]/g, '-');

// Gives the copy its own history and, when the files live inside the source account, its own files.
function fork(d, srcProfile, dstProfile) {
  const oldId = d.cliSessionId, oldCwd = d.cwd;
  if (!oldId || !oldCwd) return; // never started: nothing to fork
  const home = ls(projects).map(x => projects + '/' + x).find(x => fm.fileExistsAtPath(x + '/' + oldId + '.jsonl'));
  if (!home) throw new Error('History not found, nothing copied: ' + d.title);
  let cwd = oldCwd;
  if ((oldCwd + '/').startsWith(srcProfile + '/')) {
    const base = dstProfile + '/multiconta-files/' + oldCwd.replace(/\/+$/, '').split('/').pop();
    cwd = base; for (let i = 2; fm.fileExistsAtPath(cwd); i++) cwd = base + '-' + i;
    if (!isDir(oldCwd)) throw new Error('Files folder not found, nothing copied: ' + d.title);
    copyDir(oldCwd, cwd);
  }
  const id = ObjC.unwrap($.NSUUID.UUID.UUIDString).toLowerCase(), target = projectDir(cwd);
  if (target.split('/').pop().length > 200) throw new Error('Folder path too long: ' + cwd);
  sh.doShellScript('mkdir -p ' + q(target));
  if (isDir(home + '/' + oldId)) copyDir(home + '/' + oldId, target + '/' + id);
  if (isDir(home + '/memory') && !isDir(target + '/memory')) copyDir(home + '/memory', target + '/memory');
  const moved = p => p === oldCwd || p.startsWith(oldCwd + '/') ? cwd + p.slice(oldCwd.length) : p;
  const raw = ObjC.unwrap($.NSString.stringWithContentsOfFileEncodingError(home + '/' + oldId + '.jsonl', 4, null));
  if (raw === undefined) throw new Error('History is not readable, nothing copied: ' + d.title);
  // Only the envelope changes. Message content stays byte for byte, or signed blocks would be rejected.
  write(target + '/' + id + '.jsonl', raw.split('\n').map(l => {
    if (!l) return l;
    let o; try { o = JSON.parse(l); } catch (e) { return l; }
    if (o.sessionId === oldId) o.sessionId = id;
    if (typeof o.cwd === 'string') o.cwd = moved(o.cwd);
    return JSON.stringify(o);
  }).join('\n'));
  d.cliSessionId = id;
  if (d.lastAssistantCliSessionId === oldId) d.lastAssistantCliSessionId = id;
  ['cwd', 'originCwd', 'gitAnchorsFolderRealpath'].forEach(k => { if (typeof d[k] === 'string') d[k] = moved(d[k]); });
  if (d.folderPlace) Object.keys(d.folderPlace).forEach(k => { if (typeof d.folderPlace[k] === 'string') d.folderPlace[k] = moved(d.folderPlace[k]); });
  if (Array.isArray(d.shellFolders)) d.shellFolders = d.shellFolders.map(x => typeof x === 'string' ? moved(x) : x);
}
const sessions = d => ls(d).filter(x => /^local_.*\.json$/.test(x)).map(x => { try { return { file: x, d: read(d + '/' + x) }; } catch (e) { return null; } }).filter(Boolean);
function run(a) {
  if (a[0] === 'list') {
    return sessions(account(a[1])).sort((x, y) => (y.d.lastActivityAt || 0) - (x.d.lastActivityAt || 0))
      .map(s => [s.file.slice(6, 14), new Date(s.d.lastActivityAt || 0).toISOString().slice(0, 10), s.d.isArchived ? 'archived' : 'active', s.d.title || '(untitled)', s.d.cwd || ''].join('\t')).join('\n');
  }
  if (a[0] !== 'copy') throw new Error('Usage: list | copy');
  const apply = a.includes('--apply'), ids = a.slice(3).filter(x => x !== '--apply');
  const from = account(a[1]), to = account(a[2]), all = sessions(from), out = [];
  if (from === to) throw new Error('Source and target are the same');
  if (!ids.length) throw new Error('Pass the conversation ids');
  const picked = ids.map(id => {
    const m = id.length >= 8 ? all.filter(s => s.file.slice(6).startsWith(id)) : [];
    if (m.length !== 1) throw new Error('Id not found or ambiguous: ' + id);
    return m[0];
  });
  picked.forEach(s => {
    const dst = to + '/' + s.file, d = s.d;
    if (fm.fileExistsAtPath(dst)) { out.push('already there\t' + d.title); return; }
    if (!apply) { out.push('would copy\t' + d.title); return; }
    fork(d, a[1], a[2]);
    // Connectors, permissions and links between sessions belong to the source account.
    ['connectorKeyHolders', 'servedConnectorCalls', 'artifactsMcpVouchedCalls', 'spawnedFrom', 'startChain', 'sideSessionNotes', 'peerReceipts', 'peerMessaged'].forEach(k => delete d[k]);
    Object.assign(d, { enabledMcpTools: {}, remoteMcpServersConfig: [], sessionPermissionUpdates: [], alwaysAllowedReasons: [] });
    write(dst, JSON.stringify(d));
    out.push('copied\t' + d.title);
  });
  return out.join('\n');
}
