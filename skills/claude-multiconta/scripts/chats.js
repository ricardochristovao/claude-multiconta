// osascript -l JavaScript chats.js list <profile>
// osascript -l JavaScript chats.js copy <source-profile> <target-profile> [--apply] <id>...
// Copies only the records of Code tab conversations. Never changes or deletes the source.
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
    // Connectors, permissions and links between sessions belong to the source account.
    ['connectorKeyHolders', 'servedConnectorCalls', 'artifactsMcpVouchedCalls', 'spawnedFrom', 'startChain', 'sideSessionNotes', 'peerReceipts', 'peerMessaged'].forEach(k => delete d[k]);
    Object.assign(d, { enabledMcpTools: {}, remoteMcpServersConfig: [], sessionPermissionUpdates: [], alwaysAllowedReasons: [] });
    const data = $(JSON.stringify(d)).dataUsingEncoding(4);
    if (!fm.createFileAtPathContentsAttributes(dst, data, $({ NSFilePosixPermissions: 0o600 }))) throw new Error('Could not write: ' + d.title);
    out.push('copied\t' + d.title);
  });
  return out.join('\n');
}
