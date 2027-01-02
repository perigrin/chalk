# ABOUTME: What CORE.tpm declares of each builtin and operator, and the operators' precedence.
# ABOUTME: MADE BY tools/build-core-table.pl --write. Change CORE.tpm, never this file.
use 5.42.0;
use utf8;
use experimental 'class';

class Chalk::Grammar::Perl::CoreTable {
    # 'FIXITY NAME' => its declarations, in CORE.tpm's order. A type is a list of
    # its members, each a name or [name, the type in its brackets].
    my %DECLARED = (
        'named __CLASS__' => [
            { attributes => {  }, params => [], returns => ['Str'] },
        ],
        'named __FILE__' => [
            { attributes => {  }, params => [], returns => ['Str'] },
        ],
        'named __LINE__' => [
            { attributes => {  }, params => [], returns => ['Int'] },
        ],
        'named __PACKAGE__' => [
            { attributes => {  }, params => [], returns => ['Str'] },
        ],
        'named __SUB__' => [
            { attributes => {  }, params => [], returns => ['CodeRef', 'Undef'] },
        ],
        'named abs' => [
            { attributes => {  }, params => [{ default => '$_', name => '$number', type => ['Num'] }], returns => ['Num'] },
        ],
        'named accept' => [
            { attributes => { writes => 'new' }, params => [{ name => '*new', type => ['Glob'] }, { name => '*socket', type => ['Glob'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named alarm' => [
            { attributes => {  }, params => [{ default => '$_', name => '$seconds', type => ['Int'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named all' => [
            { attributes => {  }, params => [{ name => '\\&block', type => ['Code'] }, { name => '@list', type => ['List'] }], returns => ['Boolean'] },
        ],
        'named any' => [
            { attributes => {  }, params => [{ name => '\\&block', type => ['Code'] }, { name => '@list', type => ['List'] }], returns => ['Boolean'] },
        ],
        'named atan2' => [
            { attributes => {  }, params => [{ name => '$y', type => ['Num'] }, { name => '$x', type => ['Num'] }], returns => ['Num'] },
        ],
        'named bind' => [
            { attributes => {  }, params => [{ name => '*socket', type => ['Glob'] }, { name => '$name', type => ['Str'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named binmode' => [
            { attributes => {  }, params => [{ name => '*fh', type => ['Glob'] }, { default => '":raw"', name => '$layer', type => ['Str'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named bless' => [
            { attributes => {  }, params => [{ name => '$ref', type => ['Ref'] }, { default => '__PACKAGE__', name => '$class', type => ['Str'] }], returns => ['BlessedRef'] },
        ],
        'named break' => [
            { attributes => {  }, params => [], returns => ['None'] },
        ],
        'named caller' => [
            { attributes => {  }, params => [{ name => '$level', type => [['Optional', ['Int']]] }], returns => ['List'] },
        ],
        'named catch' => [
            { attributes => { prototype => '', strong => 1 } },
        ],
        'named chdir' => [
            { attributes => {  }, params => [{ default => 'exists($ENV{HOME}) ? $ENV{HOME} : $ENV{LOGDIR}', name => '$dir', type => ['Str', 'FileHandle'] }], returns => ['Boolean'] },
        ],
        'named chmod' => [
            { attributes => { prototype => '@' }, params => [{ name => '@list', type => ['List'] }], returns => ['Int'] },
        ],
        'named chomp' => [
            { attributes => { unary => 1 }, params => [{ default => '($_)', name => '\\@args', type => [['List', ['Str']]] }], returns => ['Int'] },
        ],
        'named chop' => [
            { attributes => { unary => 1 }, params => [{ default => '($_)', name => '\\@args', type => [['List', ['Str']]] }], returns => ['Str'] },
        ],
        'named chown' => [
            { attributes => { prototype => '@' }, params => [{ name => '@list', type => ['List'] }], returns => ['Int'] },
        ],
        'named chr' => [
            { attributes => {  }, params => [{ default => '$_', name => '$code', type => ['Int'] }], returns => ['Str'] },
        ],
        'named chroot' => [
            { attributes => {  }, params => [{ default => '$_', name => '$dir', type => ['Str'] }], returns => ['Int'] },
        ],
        'named close' => [
            { attributes => {  }, params => [{ default => 'select()', name => '*fh', type => ['Glob'] }], returns => ['Boolean'] },
        ],
        'named closedir' => [
            { attributes => {  }, params => [{ name => '*dh', type => ['Glob'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named connect' => [
            { attributes => {  }, params => [{ name => '*socket', type => ['Glob'] }, { name => '$name', type => ['Str'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named continue' => [
            { attributes => {  }, params => [], returns => ['None'] },
        ],
        'named cos' => [
            { attributes => {  }, params => [{ default => '$_', name => '$number', type => ['Num'] }], returns => ['Num'] },
        ],
        'named crypt' => [
            { attributes => {  }, params => [{ name => '$plaintext', type => ['Str'] }, { name => '$salt', type => ['Str'] }], returns => ['Str'] },
        ],
        'named dbmclose' => [
            { attributes => {  }, params => [{ name => '\\%hash', type => ['Hash'] }], returns => ['Boolean'] },
        ],
        'named dbmopen' => [
            { attributes => {  }, params => [{ name => '\\%hash', type => ['Hash'] }, { name => '$dbname', type => ['Str'] }, { name => '$mode', type => ['Int'] }], returns => [['Maybe', ['BlessedRef']]] },
        ],
        'named defined' => [
            { attributes => { strong => 1, unary => 1 }, params => [{ default => '$_', name => '$thing', type => [['Maybe', ['Scalar']]] }], returns => ['Boolean'] },
        ],
        'named delete' => [
            { attributes => { strong => 1, unary => 1 }, params => [{ default => 'die', name => '@slice', type => ['List'] }], returns => ['List'] },
            { attributes => { strong => 1, unary => 1, writes => 'element' }, params => [{ name => '$element', type => [['Maybe', ['Scalar']]] }], returns => ['Scalar'] },
        ],
        'named die' => [
            { attributes => { prototype => '@' }, params => [{ name => '@message', type => [['List', ['Str', 'Boolean', 'DualVar', 'Ref']]] }], returns => ['None'] },
        ],
        'named do' => [
            { attributes => { strong => 1, unary => 1 }, params => [{ name => '$file', type => ['Str'] }], returns => ['Any'] },
        ],
        'named dump' => [
            { attributes => { equiv => '=' }, params => [], returns => ['None'] },
        ],
        'named each' => [
            { attributes => {  }, params => [{ name => '\\%h', type => ['Hash'] }], returns => ['Str', 'Undef'] },
            { attributes => {  }, params => [{ name => '\\@a', type => ['Array'] }], returns => ['Int', 'Undef'] },
            { attributes => {  }, params => [{ name => '\\%h', type => ['Hash'] }], returns => ['List'] },
            { attributes => {  }, params => [{ name => '\\@a', type => ['Array'] }], returns => ['List'] },
        ],
        'named endgrent' => [
            { attributes => {  }, params => [], returns => ['Boolean'] },
        ],
        'named endhostent' => [
            { attributes => {  }, params => [], returns => ['Boolean'] },
        ],
        'named endnetent' => [
            { attributes => {  }, params => [], returns => ['Boolean'] },
        ],
        'named endprotoent' => [
            { attributes => {  }, params => [], returns => ['Boolean'] },
        ],
        'named endpwent' => [
            { attributes => {  }, params => [], returns => ['Boolean'] },
        ],
        'named endservent' => [
            { attributes => {  }, params => [], returns => ['Boolean'] },
        ],
        'named eof' => [
            { attributes => {  }, params => [{ default => '${^LAST_FH}', name => '*fh', type => ['Str', 'Glob'] }], returns => ['Boolean'] },
        ],
        'named eval' => [
            { attributes => { extra_args => 1, strong => 1, unary => 1 }, params => [{ default => '$_', name => '$code', type => ['Str'] }], returns => ['Any'] },
        ],
        'named evalbytes' => [
            { attributes => { extra_args => 1 }, params => [{ default => '$_', name => '$code', type => ['Str'] }], returns => ['Any'] },
        ],
        'named exists' => [
            { attributes => { strong => 1, unary => 1 }, params => [{ name => '$element', type => [['Maybe', ['Scalar']]] }], returns => ['Boolean'] },
        ],
        'named exit' => [
            { attributes => {  }, params => [{ default => 0, name => '$status', type => ['Int'] }], returns => ['None'] },
        ],
        'named exp' => [
            { attributes => {  }, params => [{ default => '$_', name => '$number', type => ['Num'] }], returns => ['Num', 'Inf'] },
        ],
        'named fc' => [
            { attributes => {  }, params => [{ default => '$_', name => '$string', type => ['Str'] }], returns => ['Str'] },
        ],
        'named fcntl' => [
            { attributes => { writes => 'argument' }, params => [{ name => '*fh', type => ['Glob'] }, { name => '$function', type => ['Int'] }, { name => '$argument', type => ['Scalar'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named fileno' => [
            { attributes => {  }, params => [{ name => '*fh', type => ['Str', 'Glob'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named flock' => [
            { attributes => {  }, params => [{ name => '*fh', type => ['Glob'] }, { name => '$operation', type => ['Int'] }], returns => ['Int'] },
        ],
        'named fork' => [
            { attributes => {  }, params => [], returns => [['Maybe', ['Int']]] },
        ],
        'named formline' => [
            { attributes => {  }, params => [{ name => '$picture', type => ['Str'] }, { name => '@list', type => ['List'] }], returns => ['Boolean'] },
        ],
        'named getc' => [
            { attributes => { tainted => 'result' }, params => [{ default => '*STDIN', name => '*fh', type => ['Glob'] }], returns => ['Str', 'Undef'] },
        ],
        'named getgrent' => [
            { attributes => {  }, params => [], returns => ['List'] },
        ],
        'named getgrgid' => [
            { attributes => {  }, params => [{ name => '$gid', type => ['Int'] }], returns => ['List'] },
        ],
        'named getgrnam' => [
            { attributes => {  }, params => [{ name => '$name', type => ['Str'] }], returns => ['List'] },
        ],
        'named gethostbyaddr' => [
            { attributes => {  }, params => [{ name => '$addr', type => ['Str'] }, { name => '$addrtype', type => ['Int'] }], returns => ['List'] },
        ],
        'named gethostbyname' => [
            { attributes => {  }, params => [{ name => '$name', type => ['Str'] }], returns => ['List'] },
        ],
        'named gethostent' => [
            { attributes => {  }, params => [], returns => ['List'] },
        ],
        'named getlogin' => [
            { attributes => {  }, params => [], returns => ['Str', 'Undef'] },
        ],
        'named getnetbyaddr' => [
            { attributes => {  }, params => [{ name => '$addr', type => ['Int'] }, { name => '$addrtype', type => ['Int'] }], returns => ['List'] },
        ],
        'named getnetbyname' => [
            { attributes => {  }, params => [{ name => '$name', type => ['Str'] }], returns => ['List'] },
        ],
        'named getnetent' => [
            { attributes => {  }, params => [], returns => ['List'] },
        ],
        'named getpeername' => [
            { attributes => {  }, params => [{ name => '*socket', type => ['Glob'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named getpgrp' => [
            { attributes => {  }, params => [{ default => 0, name => '$pid', type => ['Int'] }], returns => ['Int'] },
        ],
        'named getppid' => [
            { attributes => {  }, params => [], returns => ['Int'] },
        ],
        'named getpriority' => [
            { attributes => {  }, params => [{ name => '$which', type => ['Int'] }, { name => '$who', type => ['Int'] }], returns => ['Int'] },
        ],
        'named getprotobyname' => [
            { attributes => {  }, params => [{ name => '$name', type => ['Str'] }], returns => ['List'] },
        ],
        'named getprotobynumber' => [
            { attributes => { prototype => '$;' }, params => [{ name => '$number', type => ['Int'] }], returns => ['List'] },
        ],
        'named getprotoent' => [
            { attributes => {  }, params => [], returns => ['List'] },
        ],
        'named getpwent' => [
            { attributes => { tainted => 'list' }, params => [], returns => ['List'] },
        ],
        'named getpwnam' => [
            { attributes => { tainted => 'list' }, params => [{ name => '$name', type => ['Str'] }], returns => ['List'] },
        ],
        'named getpwuid' => [
            { attributes => { tainted => 'list' }, params => [{ name => '$uid', type => ['Int'] }], returns => ['List'] },
        ],
        'named getservbyname' => [
            { attributes => {  }, params => [{ name => '$name', type => ['Str'] }, { name => '$proto', type => ['Str'] }], returns => ['List'] },
        ],
        'named getservbyport' => [
            { attributes => {  }, params => [{ name => '$port', type => ['Int'] }, { name => '$proto', type => ['Str'] }], returns => ['List'] },
        ],
        'named getservent' => [
            { attributes => {  }, params => [], returns => ['List'] },
        ],
        'named getsockname' => [
            { attributes => {  }, params => [{ name => '*socket', type => ['Glob'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named getsockopt' => [
            { attributes => {  }, params => [{ name => '*socket', type => ['Glob'] }, { name => '$level', type => ['Int'] }, { name => '$optname', type => ['Int'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named glob' => [
            { attributes => { prototype => '_;', strong => 1, tainted => 'result' }, params => [{ default => '$_', name => '$pattern', type => ['Str'] }], returns => ['List'] },
        ],
        'named gmtime' => [
            { attributes => {  }, params => [{ default => 'time', name => '$time', type => ['Int'] }], returns => [['Maybe', ['Str']]] },
            { attributes => {  }, params => [{ default => 'time', name => '$time', type => ['Int'] }], returns => [['List', ['Int']]] },
        ],
        'named goto' => [
            { attributes => { equiv => '=', extra_args => 1, strong => 1, unary => 1 }, params => [{ default => '""', name => '$label', type => ['Str', 'Code'] }], returns => ['None'] },
        ],
        'named hex' => [
            { attributes => {  }, params => [{ default => '$_', name => '$string', type => ['Str'] }], returns => ['Int', 'Inf'] },
        ],
        'named index' => [
            { attributes => {  }, params => [{ name => '$string', type => ['Str'] }, { name => '$substring', type => ['Str'] }, { default => 0, name => '$position', type => ['Int'] }], returns => ['Int'] },
        ],
        'named int' => [
            { attributes => {  }, params => [{ default => '$_', name => '$number', type => ['Num'] }], returns => ['Int'] },
        ],
        'named ioctl' => [
            { attributes => { writes => 'argument' }, params => [{ name => '*fh', type => ['Glob'] }, { name => '$function', type => ['Int'] }, { name => '$argument', type => ['Scalar'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named isa' => [
            { attributes => { prototype => 1 }, params => [] },
        ],
        'named join' => [
            { attributes => {  }, params => [{ name => '$separator', type => ['Str'] }, { name => '@list', type => ['List'] }], returns => ['Str'] },
        ],
        'named keys' => [
            { attributes => {  }, params => [{ name => '\\%h', type => ['Hash'] }], returns => ['Int'] },
            { attributes => {  }, params => [{ name => '\\@a', type => ['Array'] }], returns => ['Int'] },
            { attributes => { elements => 'keys' }, params => [{ name => '\\%h', type => ['Hash'] }], returns => [['List', ['Str']]] },
            { attributes => { elements => 'keys' }, params => [{ name => '\\@a', type => ['Array'] }], returns => [['List', ['Int']]] },
        ],
        'named kill' => [
            { attributes => { prototype => '@' }, params => [{ name => '@list', type => ['List'] }], returns => ['Int'] },
        ],
        'named lc' => [
            { attributes => {  }, params => [{ default => '$_', name => '$string', type => ['Str'] }], returns => ['Str'] },
        ],
        'named lcfirst' => [
            { attributes => {  }, params => [{ default => '$_', name => '$string', type => ['Str'] }], returns => ['Str'] },
        ],
        'named length' => [
            { attributes => {  }, params => [{ default => '$_', name => '$string', type => [['Maybe', ['Str']]] }], returns => ['Int'] },
        ],
        'named link' => [
            { attributes => {  }, params => [{ name => '$old', type => ['Str'] }, { name => '$new', type => ['Str'] }], returns => ['Int'] },
        ],
        'named listen' => [
            { attributes => {  }, params => [{ name => '*socket', type => ['Glob'] }, { name => '$queuesize', type => ['Int'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named localtime' => [
            { attributes => {  }, params => [{ default => 'time', name => '$time', type => ['Int'] }], returns => [['Maybe', ['Str']]] },
            { attributes => {  }, params => [{ default => 'time', name => '$time', type => ['Int'] }], returns => [['List', ['Int']]] },
        ],
        'named lock' => [
            { attributes => { prototype => '\\[$@%&*]' } },
        ],
        'named log' => [
            { attributes => {  }, params => [{ default => '$_', name => '$number', type => ['Num'] }], returns => ['Num'] },
        ],
        'named lstat' => [
            { attributes => {  }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['List'] },
            { attributes => {  }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean'] },
        ],
        'named method' => [
            { attributes => { prototype => 1 }, params => [] },
        ],
        'named mkdir' => [
            { attributes => {  }, params => [{ default => '$_', name => '$dir', type => ['Str'] }, { default => '0777', name => '$mode', type => ['Int'] }], returns => ['Int'] },
        ],
        'named msgctl' => [
            { attributes => { writes => 'arg' }, params => [{ name => '$id', type => ['Int'] }, { name => '$cmd', type => ['Int'] }, { name => '$arg', type => ['Scalar'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named msgget' => [
            { attributes => {  }, params => [{ name => '$key', type => ['Int'] }, { name => '$flags', type => ['Int'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named msgrcv' => [
            { attributes => { tainted => 'var', writes => 'var' }, params => [{ name => '$id', type => ['Int'] }, { name => '$var', type => ['Scalar'] }, { name => '$size', type => ['Int'] }, { name => '$type', type => ['Int'] }, { name => '$flags', type => ['Int'] }], returns => ['Int'] },
        ],
        'named msgsnd' => [
            { attributes => {  }, params => [{ name => '$id', type => ['Int'] }, { name => '$msg', type => ['Str'] }, { name => '$flags', type => ['Int'] }], returns => ['Int'] },
        ],
        'named not' => [
            { attributes => { extra_args => 1, prototype => '$;' }, params => [{ name => '$x', type => ['Scalar'] }], returns => ['Boolean'] },
        ],
        'named oct' => [
            { attributes => {  }, params => [{ default => '$_', name => '$string', type => ['Str'] }], returns => ['Int', 'Inf'] },
        ],
        'named open' => [
            { attributes => { writes => 'fh' }, params => [{ name => '*fh', type => ['Glob'] }, { default => '${*$fh}', name => '$mode', type => ['Str'] }, { name => '@list', type => ['List'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named opendir' => [
            { attributes => { writes => 'dh' }, params => [{ name => '*dh', type => ['Glob'] }, { name => '$dir', type => ['Str'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named ord' => [
            { attributes => {  }, params => [{ default => '$_', name => '$string', type => ['Str'] }], returns => ['Int'] },
        ],
        'named pack' => [
            { attributes => {  }, params => [{ name => '$template', type => ['Str'] }, { name => '@list', type => ['List'] }], returns => ['Str'] },
        ],
        'named pipe' => [
            { attributes => { writes => 'read, write' }, params => [{ name => '*read', type => ['Glob'] }, { name => '*write', type => ['Glob'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named pop' => [
            { attributes => {  }, params => [{ default => '@_', name => '\\@array', type => ['Array'] }], returns => ['Scalar'] },
        ],
        'named pos' => [
            { attributes => { prototype => ';\\[$*]', strong => 1 } },
        ],
        'named prototype' => [
            { attributes => { extra_args => 1, strong => 1 }, params => [{ default => '$_', name => '$function', type => ['Str', 'Code'] }], returns => ['Str', 'Undef'] },
        ],
        'named push' => [
            { attributes => {  }, params => [{ name => '\\@array', type => ['Array'] }, { name => '@list', type => ['List'] }], returns => ['Int'] },
        ],
        'named quotemeta' => [
            { attributes => {  }, params => [{ default => '$_', name => '$string', type => ['Str'] }], returns => ['Str'] },
        ],
        'named rand' => [
            { attributes => {  }, params => [{ default => 1, name => '$max', type => ['Num'] }], returns => ['Num'] },
        ],
        'named read' => [
            { attributes => { tainted => 'buffer', writes => 'buffer' }, params => [{ name => '*fh', type => ['Glob'] }, { name => '\\$buffer', type => ['Scalar'] }, { name => '$length', type => ['Int'] }, { default => 0, name => '$offset', type => ['Int'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named readdir' => [
            { attributes => { tainted => 'result' }, params => [{ name => '*dh', type => ['Glob'] }], returns => ['List'] },
        ],
        'named readline' => [
            { attributes => { tainted => 'result' }, params => [{ default => '*ARGV', name => '*fh', type => ['Glob'] }], returns => ['Str', 'Undef'] },
            { attributes => { tainted => 'result' }, params => [{ default => '*ARGV', name => '*fh', type => ['Glob'] }], returns => [['List', ['Str']]] },
        ],
        'named readlink' => [
            { attributes => { tainted => 'result' }, params => [{ default => '$_', name => '$path', type => ['Str'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named readpipe' => [
            { attributes => { tainted => 'result' }, params => [{ default => '$_', name => '$command', type => ['Str'] }], returns => [['Maybe', ['Str']]] },
            { attributes => { tainted => 'result' }, params => [{ default => '$_', name => '$command', type => ['Str'] }], returns => [['List', ['Str']]] },
        ],
        'named recv' => [
            { attributes => { tainted => 'buffer', writes => 'buffer' }, params => [{ name => '*socket', type => ['Glob'] }, { name => '\\$buffer', type => ['Scalar'] }, { name => '$length', type => ['Int'] }, { name => '$flags', type => ['Int'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named ref' => [
            { attributes => {  }, params => [{ default => '$_', name => '$thing', type => ['Scalar'] }], returns => ['Str'] },
        ],
        'named rename' => [
            { attributes => {  }, params => [{ name => '$old', type => ['Str'] }, { name => '$new', type => ['Str'] }], returns => ['Int'] },
        ],
        'named reset' => [
            { attributes => {  }, params => [{ name => '$chars', type => [['Optional', ['Str']]] }], returns => ['Boolean'] },
        ],
        'named return' => [
            { attributes => { strong => 1 }, params => [{ name => '@values', type => [['List', ['Any']]] }], returns => ['Any'] },
        ],
        'named reverse' => [
            { attributes => { prototype => '@' }, params => [{ default => '($_)', name => '@list', type => ['List'] }], returns => ['Str'] },
            { attributes => { elements => 'list', prototype => '@' }, params => [{ name => '@list', type => ['List'] }], returns => ['List'] },
        ],
        'named rewinddir' => [
            { attributes => {  }, params => [{ name => '*dh', type => ['Glob'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named rindex' => [
            { attributes => {  }, params => [{ name => '$string', type => ['Str'] }, { name => '$substring', type => ['Str'] }, { default => 'length($string)', name => '$position', type => ['Int'] }], returns => ['Int'] },
        ],
        'named rmdir' => [
            { attributes => {  }, params => [{ default => '$_', name => '$dir', type => ['Str'] }], returns => ['Int'] },
        ],
        'named scalar' => [
            { attributes => { extra_args => 1, strong => 1 }, params => [{ name => '$expr', type => ['Scalar'] }], returns => ['Scalar'] },
        ],
        'named seek' => [
            { attributes => {  }, params => [{ name => '*fh', type => ['Glob'] }, { name => '$position', type => ['Int'] }, { name => '$whence', type => ['Int'] }], returns => ['Boolean'] },
        ],
        'named seekdir' => [
            { attributes => {  }, params => [{ name => '*dh', type => ['Glob'] }, { name => '$position', type => ['Int'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named select' => [
            { attributes => {  }, params => [], returns => ['Str'] },
            { attributes => { writes => 'fh' }, params => [{ name => '$fh', type => ['FileHandle'] }], returns => ['Str'] },
            { attributes => {  }, params => [{ name => '$r' }, { name => '$w' }, { name => '$e' }, { name => '$timeout', type => ['Num', 'Undef'] }], returns => ['List'] },
        ],
        'named semctl' => [
            { attributes => { writes => 'arg' }, params => [{ name => '$id', type => ['Int'] }, { name => '$semnum', type => ['Int'] }, { name => '$cmd', type => ['Int'] }, { name => '$arg', type => ['Scalar'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named semget' => [
            { attributes => {  }, params => [{ name => '$key', type => ['Int'] }, { name => '$nsems', type => ['Int'] }, { name => '$flags', type => ['Int'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named semop' => [
            { attributes => {  }, params => [{ name => '$id', type => ['Int'] }, { name => '$opstring', type => ['Str'] }], returns => ['Int'] },
        ],
        'named send' => [
            { attributes => {  }, params => [{ name => '*socket', type => ['Glob'] }, { name => '$msg', type => ['Str'] }, { name => '$flags', type => ['Int'] }, { name => '$to', type => [['Optional', ['Str']]] }], returns => [['Maybe', ['Int']]] },
        ],
        'named setgrent' => [
            { attributes => {  }, params => [], returns => ['Boolean'] },
        ],
        'named sethostent' => [
            { attributes => {  }, params => [{ name => '$stayopen', type => ['Scalar'] }], returns => ['Boolean'] },
        ],
        'named setnetent' => [
            { attributes => {  }, params => [{ name => '$stayopen', type => ['Scalar'] }], returns => ['Boolean'] },
        ],
        'named setpgrp' => [
            { attributes => {  }, params => [{ default => 0, name => '$pid', type => ['Int'] }, { default => 0, name => '$pgrp', type => ['Int'] }], returns => ['Int'] },
        ],
        'named setpriority' => [
            { attributes => {  }, params => [{ name => '$which', type => ['Int'] }, { name => '$who', type => ['Int'] }, { name => '$priority', type => ['Int'] }], returns => ['Int'] },
        ],
        'named setprotoent' => [
            { attributes => {  }, params => [{ name => '$stayopen', type => ['Scalar'] }], returns => ['Boolean'] },
        ],
        'named setpwent' => [
            { attributes => {  }, params => [], returns => ['Boolean'] },
        ],
        'named setservent' => [
            { attributes => {  }, params => [{ name => '$stayopen', type => ['Scalar'] }], returns => ['Boolean'] },
        ],
        'named setsockopt' => [
            { attributes => {  }, params => [{ name => '*socket', type => ['Glob'] }, { name => '$level', type => ['Int'] }, { name => '$optname', type => ['Int'] }, { name => '$optval', type => ['Scalar'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named shift' => [
            { attributes => {  }, params => [{ default => '@_', name => '\\@array', type => ['Array'] }], returns => ['Scalar'] },
        ],
        'named shmctl' => [
            { attributes => { writes => 'arg' }, params => [{ name => '$id', type => ['Int'] }, { name => '$cmd', type => ['Int'] }, { name => '$arg', type => ['Scalar'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named shmget' => [
            { attributes => {  }, params => [{ name => '$key', type => ['Int'] }, { name => '$size', type => ['Int'] }, { name => '$flags', type => ['Int'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named shmread' => [
            { attributes => { tainted => 'var', writes => 'var' }, params => [{ name => '$id', type => ['Int'] }, { name => '$var', type => ['Scalar'] }, { name => '$pos', type => ['Int'] }, { name => '$size', type => ['Int'] }], returns => ['Int'] },
        ],
        'named shmwrite' => [
            { attributes => {  }, params => [{ name => '$id', type => ['Int'] }, { name => '$string', type => ['Str'] }, { name => '$pos', type => ['Int'] }, { name => '$size', type => ['Int'] }], returns => ['Int'] },
        ],
        'named shutdown' => [
            { attributes => {  }, params => [{ name => '*socket', type => ['Glob'] }, { name => '$how', type => ['Int'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named sin' => [
            { attributes => {  }, params => [{ default => '$_', name => '$number', type => ['Num'] }], returns => ['Num'] },
        ],
        'named sleep' => [
            { attributes => {  }, params => [{ name => '$seconds', type => [['Optional', ['Int']]] }], returns => ['Int'] },
        ],
        'named socket' => [
            { attributes => { writes => 'socket' }, params => [{ name => '*socket', type => ['Glob'] }, { name => '$domain', type => ['Int'] }, { name => '$type', type => ['Int'] }, { name => '$protocol', type => ['Int'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named socketpair' => [
            { attributes => { writes => 'socket1, socket2' }, params => [{ name => '*socket1', type => ['Glob'] }, { name => '*socket2', type => ['Glob'] }, { name => '$domain', type => ['Int'] }, { name => '$type', type => ['Int'] }, { name => '$protocol', type => ['Int'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named splice' => [
            { attributes => { elements => 'container' }, params => [{ name => '\\@array', type => ['Array'] }, { default => 0, name => '$offset', type => ['Int'] }, { default => 'scalar(@array)', name => '$length', type => ['Int'] }, { name => '@list', type => ['List'] }], returns => ['List'] },
        ],
        'named split' => [
            { attributes => { listop => 1, strong => 1 }, params => [{ default => '\' \'', name => '$pattern', type => ['Regex'] }, { default => '$_', name => '$string', type => ['Str'] }, { default => 0, name => '$limit', type => ['Int'] }], returns => ['Int'] },
            { attributes => { listop => 1, strong => 1 }, params => [{ default => '\' \'', name => '$pattern', type => ['Regex'] }, { default => '$_', name => '$string', type => ['Str'] }, { default => 0, name => '$limit', type => ['Int'] }], returns => [['List', ['Str', 'Undef']]] },
        ],
        'named sprintf' => [
            { attributes => {  }, params => [{ name => '$format', type => ['Str'] }, { name => '@list', type => ['List'] }], returns => ['Str'] },
        ],
        'named sqrt' => [
            { attributes => {  }, params => [{ default => '$_', name => '$number', type => ['Num'] }], returns => ['Num'] },
        ],
        'named srand' => [
            { attributes => {  }, params => [{ name => '$seed', type => [['Optional', ['Int']]] }], returns => ['Str'] },
        ],
        'named stat' => [
            { attributes => {  }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['List'] },
            { attributes => {  }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean'] },
        ],
        'named study' => [
            { attributes => { strong => 1 }, params => [{ default => '$_', name => '$string', type => ['Str'] }], returns => ['Boolean'] },
        ],
        'named substr' => [
            { attributes => {  }, params => [{ name => '$string', type => ['Str'] }, { name => '$offset', type => ['Num'] }, { default => 'length($string)', name => '$length', type => ['Num'] }, { name => '$replacement', type => [['Optional', ['Str']]] }], returns => ['Str'] },
        ],
        'named symlink' => [
            { attributes => {  }, params => [{ name => '$old', type => ['Str'] }, { name => '$new', type => ['Str'] }], returns => ['Int'] },
        ],
        'named syscall' => [
            { attributes => {  }, params => [{ name => '$number', type => ['Int'] }, { name => '@args', type => ['List'] }], returns => ['Int'] },
        ],
        'named sysopen' => [
            { attributes => { writes => 'fh' }, params => [{ name => '*fh', type => ['Glob'] }, { name => '$path', type => ['Str'] }, { name => '$mode', type => ['Int'] }, { default => '0666', name => '$perms', type => ['Int'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named sysread' => [
            { attributes => { tainted => 'buffer', writes => 'buffer' }, params => [{ name => '*fh', type => ['Glob'] }, { name => '\\$buffer', type => ['Scalar'] }, { name => '$length', type => ['Int'] }, { default => 0, name => '$offset', type => ['Int'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named sysseek' => [
            { attributes => {  }, params => [{ name => '*fh', type => ['Glob'] }, { name => '$position', type => ['Int'] }, { name => '$whence', type => ['Int'] }], returns => [['Maybe', ['Str']]] },
        ],
        'named syswrite' => [
            { attributes => {  }, params => [{ name => '*fh', type => ['Glob'] }, { name => '$string', type => ['Str'] }, { default => 'length($string)', name => '$length', type => ['Int'] }, { default => 0, name => '$offset', type => ['Int'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named tell' => [
            { attributes => {  }, params => [{ default => '${^LAST_FH}', name => '*fh', type => ['Glob'] }], returns => ['Int'] },
        ],
        'named telldir' => [
            { attributes => {  }, params => [{ name => '*dh', type => ['Glob'] }], returns => [['Maybe', ['Int']]] },
        ],
        'named tie' => [
            { attributes => { prototype => '\\[$@%*]$@' } },
        ],
        'named tied' => [
            { attributes => { prototype => '\\[$@%*]' } },
        ],
        'named time' => [
            { attributes => {  }, params => [], returns => ['Int'] },
        ],
        'named times' => [
            { attributes => {  }, params => [], returns => [['List', ['Num']]] },
        ],
        'named truncate' => [
            { attributes => {  }, params => [{ name => '$file', type => ['Str', 'FileHandle'] }, { name => '$length', type => ['Int'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named uc' => [
            { attributes => {  }, params => [{ default => '$_', name => '$string', type => ['Str'] }], returns => ['Str'] },
        ],
        'named ucfirst' => [
            { attributes => {  }, params => [{ default => '$_', name => '$string', type => ['Str'] }], returns => ['Str'] },
        ],
        'named umask' => [
            { attributes => {  }, params => [{ name => '$mask', type => [['Optional', ['Int']]] }], returns => ['Int'] },
        ],
        'named undef' => [
            { attributes => { prototype => ';\\[$@%&*]', strong => 1 } },
        ],
        'named unlink' => [
            { attributes => { prototype => '@' }, params => [{ default => '($_)', name => '@files', type => [['List', ['Str']]] }], returns => ['Int'] },
        ],
        'named unpack' => [
            { attributes => {  }, params => [{ name => '$template', type => ['Str'] }, { default => '$_', name => '$string', type => ['Str'] }], returns => ['List'] },
        ],
        'named unshift' => [
            { attributes => {  }, params => [{ name => '\\@array', type => ['Array'] }, { name => '@list', type => ['List'] }], returns => ['Int'] },
        ],
        'named untie' => [
            { attributes => { prototype => '\\[$@%*]' } },
        ],
        'named utime' => [
            { attributes => { prototype => '@' }, params => [{ name => '@list', type => ['List'] }], returns => ['Int'] },
        ],
        'named values' => [
            { attributes => {  }, params => [{ name => '\\%h', type => ['Hash'] }], returns => ['Int'] },
            { attributes => {  }, params => [{ name => '\\@a', type => ['Array'] }], returns => ['Int'] },
            { attributes => { elements => 'container' }, params => [{ name => '\\%h', type => ['Hash'] }], returns => ['List'] },
            { attributes => { elements => 'container' }, params => [{ name => '\\@a', type => ['Array'] }], returns => ['List'] },
        ],
        'named vec' => [
            { attributes => {  }, params => [{ name => '$string', type => ['Str'] }, { name => '$offset', type => ['Int'] }, { name => '$bits', type => ['Int'] }], returns => ['Int'] },
        ],
        'named wait' => [
            { attributes => {  }, params => [], returns => ['Int'] },
        ],
        'named waitpid' => [
            { attributes => {  }, params => [{ name => '$pid', type => ['Int'] }, { name => '$flags', type => ['Int'] }], returns => ['Int'] },
        ],
        'named wantarray' => [
            { attributes => {  }, params => [], returns => ['Boolean', 'Undef'] },
        ],
        'named warn' => [
            { attributes => { prototype => '@' }, params => [{ name => '@message', type => [['List', ['Str', 'Boolean', 'DualVar', 'Ref']]] }], returns => ['Boolean'] },
        ],
        'named write' => [
            { attributes => {  }, params => [{ default => 'select()', name => '*fh', type => ['Glob'] }], returns => ['Boolean'] },
        ],
        'named print' => [
            { attributes => { strong => 1 }, params => [{ default => 'select()', invocant => 1, name => '$fh', type => ['FileHandle'] }, { default => '($_)', name => '@args', type => [['List', ['Str']]] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named printf' => [
            { attributes => { strong => 1 }, params => [{ default => 'select()', invocant => 1, name => '$fh', type => ['FileHandle'] }, { default => '($_)', name => '@args', type => ['List'] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named say' => [
            { attributes => { strong => 1 }, params => [{ default => 'select()', invocant => 1, name => '$fh', type => ['FileHandle'] }, { default => '($_)', name => '@args', type => [['List', ['Str']]] }], returns => [['Maybe', ['Boolean']]] },
        ],
        'named exec' => [
            { attributes => { may_exit => 1 }, params => [{ default => '$args[0]', invocant => 1, name => '$program', type => ['Str'] }, { name => '@args', type => [['List', ['Str']]] }], returns => ['Int'] },
        ],
        'named system' => [
            { attributes => {  }, params => [{ default => '$args[0]', invocant => 1, name => '$program', type => ['Str'] }, { name => '@args', type => [['List', ['Str']]] }], returns => ['Int'] },
        ],
        'named grep' => [
            { attributes => { elements => 'list', strong => 1 }, params => [{ name => '&block', type => ['Code'] }, { default => 'die', name => '@list', type => ['List'] }], returns => ['List'] },
            { attributes => { elements => 'list', strong => 1 }, params => [{ name => '$expr', type => ['Scalar'] }, { name => '@list', type => ['List'] }], returns => ['List'] },
        ],
        'named map' => [
            { attributes => { elements => 'result', strong => 1 }, params => [{ name => '&block', type => ['Code'] }, { default => 'die', name => '@list', type => ['List'] }], returns => ['List'] },
            { attributes => { elements => 'result', strong => 1 }, params => [{ name => '$expr', type => ['Scalar'] }, { name => '@list', type => ['List'] }], returns => ['List'] },
        ],
        'named sort' => [
            { attributes => { elements => 'list', strong => 1 }, params => [{ name => '&block', type => ['Code'] }, { default => 'die', name => '@list', type => ['List'] }], returns => ['List'] },
            { attributes => { elements => 'list', strong => 1 }, params => [{ default => 'die', name => '@list', type => ['List'] }], returns => ['List'] },
            { attributes => { elements => 'list', strong => 1 }, params => [{ invocant => 1, name => '$by', type => ['Code', 'Str'] }, { default => 'die', name => '@list', type => ['List'] }], returns => ['List'] },
            { attributes => { strong => 1 }, params => [{ name => '&block', type => ['Code'] }, { default => 'die', name => '@list', type => ['List'] }], returns => ['Undef'] },
            { attributes => { strong => 1 }, params => [{ default => 'die', name => '@list', type => ['List'] }], returns => ['Undef'] },
            { attributes => { strong => 1 }, params => [{ invocant => 1, name => '$by', type => ['Code', 'Str'] }, { default => 'die', name => '@list', type => ['List'] }], returns => ['Undef'] },
        ],
        'infix +' => [
            { attributes => { assoc => 'left', infix => 'ADD', tighter => '<<' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Num', 'Inf'] },
        ],
        'infix -' => [
            { attributes => { infix => 'ADD' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Num', 'Inf'] },
        ],
        'infix *' => [
            { attributes => { assoc => 'left', infix => 'MUL', tighter => '+' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Num', 'Inf'] },
        ],
        'infix /' => [
            { attributes => { infix => 'MUL' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Num', 'Inf'] },
        ],
        'infix %' => [
            { attributes => { infix => 'MUL' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Num'] },
        ],
        'infix **' => [
            { attributes => { assoc => 'right', infix => 'POW', tighter => '!' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Num', 'NaN', 'Inf'] },
        ],
        'infix .' => [
            { attributes => { infix => 'ADD' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix x' => [
            { attributes => { infix => 'MUL' }, params => [{ name => '@l', type => ['List'] }, { name => '$n', type => ['Int'] }], returns => ['List'] },
            { attributes => { infix => 'MUL' }, params => [{ name => '$s', type => ['Str'] }, { name => '$n', type => ['Int'] }], returns => ['Str'] },
        ],
        'infix ==' => [
            { attributes => { assoc => 'chain_na', infix => 'EQUALITY', tighter => '&' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Boolean'] },
        ],
        'infix !=' => [
            { attributes => { infix => 'EQUALITY' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Boolean'] },
        ],
        'infix <' => [
            { attributes => { assoc => 'chained', infix => 'RELATION', tighter => '==' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Boolean'] },
        ],
        'infix >' => [
            { attributes => { infix => 'RELATION' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Boolean'] },
        ],
        'infix <=' => [
            { attributes => { infix => 'RELATION' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Boolean'] },
        ],
        'infix >=' => [
            { attributes => { infix => 'RELATION' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Boolean'] },
        ],
        'infix <=>' => [
            { attributes => { assoc => 'nonassoc', equiv => '==', infix => 'ORDERING' }, params => [{ name => '$x', type => ['Num'] }, { name => '$y', type => ['Num'] }], returns => ['Int', 'Undef'] },
        ],
        'infix eq' => [
            { attributes => { infix => 'EQUALITY' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Boolean'] },
        ],
        'infix ne' => [
            { attributes => { infix => 'EQUALITY' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Boolean'] },
        ],
        'infix lt' => [
            { attributes => { infix => 'RELATION' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Boolean'] },
        ],
        'infix gt' => [
            { attributes => { infix => 'RELATION' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Boolean'] },
        ],
        'infix le' => [
            { attributes => { infix => 'RELATION' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Boolean'] },
        ],
        'infix ge' => [
            { attributes => { infix => 'RELATION' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Boolean'] },
        ],
        'infix cmp' => [
            { attributes => { assoc => 'nonassoc', infix => 'ORDERING' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Int'] },
        ],
        'infix ~~' => [
            { attributes => { assoc => 'nonassoc', infix => 'EQUALITY' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Boolean'] },
        ],
        'infix &&' => [
            { attributes => { assoc => 'left', infix => 'LOGICAL_AND', tighter => '||' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Any'] },
        ],
        'infix ||' => [
            { attributes => { assoc => 'left', infix => 'LOGICAL_OR', tighter => '..' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Any'] },
        ],
        'infix //' => [
            { attributes => { infix => 'LOGICAL_OR' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Any'] },
        ],
        'infix and' => [
            { attributes => { assoc => 'left', infix => 'LOGICAL_AND_LOW', tighter => 'or' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Any'] },
        ],
        'infix or' => [
            { attributes => { assoc => 'left', infix => 'LOGICAL_OR_LOW' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Any'] },
        ],
        'infix xor' => [
            { attributes => { infix => 'LOGICAL_OR_LOW' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Boolean'] },
        ],
        'infix ^^' => [
            { attributes => { infix => 'LOGICAL_OR' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Boolean'] },
        ],
        'infix &' => [
            { attributes => { assoc => 'left', infix => 'BITAND', tighter => '|' }, params => [{ name => '$x', type => ['Int'] }, { name => '$y', type => ['Int'] }], returns => ['Int'] },
            { attributes => { infix => 'BITAND' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix |' => [
            { attributes => { assoc => 'left', infix => 'BITOR', tighter => '&&' }, params => [{ name => '$x', type => ['Int'] }, { name => '$y', type => ['Int'] }], returns => ['Int'] },
            { attributes => { infix => 'BITOR' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix ^' => [
            { attributes => { infix => 'BITOR' }, params => [{ name => '$x', type => ['Int'] }, { name => '$y', type => ['Int'] }], returns => ['Int'] },
            { attributes => { infix => 'BITOR' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix <<' => [
            { attributes => { assoc => 'left', infix => 'SHIFT', tighter => '<' }, params => [{ name => '$x', type => ['Int'] }, { name => '$y', type => ['Int'] }], returns => ['Int'] },
        ],
        'infix >>' => [
            { attributes => { infix => 'SHIFT' }, params => [{ name => '$x', type => ['Int'] }, { name => '$y', type => ['Int'] }], returns => ['Int'] },
        ],
        'infix &.' => [
            { attributes => { infix => 'BITAND' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix |.' => [
            { attributes => { infix => 'BITOR' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix ^.' => [
            { attributes => { infix => 'BITOR' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix isa' => [
            { attributes => { assoc => 'nonassoc', equiv => '<', infix => 'ISA' }, params => [{ name => '$x', type => ['Scalar'] }, { name => '$y', type => ['Str'] }], returns => ['Boolean'] },
        ],
        'infix =~' => [
            { attributes => { assoc => 'left', infix => 'MATCHRE', tighter => '*' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Regex'] }], returns => ['List'] },
            { attributes => { infix => 'MATCHRE' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Regex'] }], returns => ['Boolean', 'Str'] },
        ],
        'infix !~' => [
            { attributes => { infix => 'MATCHRE' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Regex'] }], returns => ['Boolean'] },
        ],
        'infix ..' => [
            { attributes => { assoc => 'nonassoc', infix => 'RANGE', tighter => '=' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['List'] },
            { attributes => { infix => 'RANGE' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Str'] },
        ],
        'infix ...' => [
            { attributes => { infix => 'RANGE' }, params => [{ name => '$x', type => ['Str'] }, { name => '$y', type => ['Str'] }], returns => ['List'] },
            { attributes => { infix => 'RANGE' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Str'] },
        ],
        'infix =' => [
            { attributes => { assoc => 'right', infix => 'ASSIGN', tighter => 'not' }, params => [{ name => '$x', type => ['Any'] }, { name => '$y', type => ['Any'] }], returns => ['Any'] },
        ],
        'infix +=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Num'] }], returns => ['Num', 'Inf'] },
        ],
        'infix -=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Num'] }], returns => ['Num', 'Inf'] },
        ],
        'infix *=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Num'] }], returns => ['Num', 'Inf'] },
        ],
        'infix /=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Num'] }], returns => ['Num', 'Inf'] },
        ],
        'infix **=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Num'] }], returns => ['Num', 'NaN', 'Inf'] },
        ],
        'infix %=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Num'] }], returns => ['Num'] },
        ],
        'infix .=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix x=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Int'] }], returns => ['Str'] },
        ],
        'infix &=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Int'] }], returns => ['Int'] },
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix |=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Int'] }], returns => ['Int'] },
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix ^=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Int'] }], returns => ['Int'] },
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix <<=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Int'] }], returns => ['Int'] },
        ],
        'infix >>=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Int'] }], returns => ['Int'] },
        ],
        'infix &.=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix |.=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix ^.=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Str'] }], returns => ['Str'] },
        ],
        'infix &&=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Scalar'] }], returns => ['Scalar'] },
        ],
        'infix ||=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Scalar'] }], returns => ['Scalar'] },
        ],
        'infix //=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Scalar'] }], returns => ['Scalar'] },
        ],
        'infix ^^=' => [
            { attributes => { infix => 'ASSIGN' }, params => [{ name => '\\$x', type => ['Scalar'] }, { name => '$y', type => ['Scalar'] }], returns => ['Boolean'] },
        ],
        'infix ,' => [
            { attributes => { assoc => 'left', infix => 'COMMA', looser => '=' }, params => [{ name => '@l', type => ['List'] }, { name => '@r', type => ['List'] }], returns => ['List'] },
            { attributes => { infix => 'COMMA' }, params => [{ name => '$l', type => ['Scalar'] }, { name => '$r', type => ['Scalar'] }], returns => ['Scalar'] },
        ],
        'infix =>' => [
            { attributes => { infix => 'COMMA' }, params => [{ bareword => 1, name => '@lhs', type => ['List'] }, { name => '@rhs', type => ['List'] }], returns => ['List'] },
            { attributes => { infix => 'COMMA' }, params => [{ bareword => 1, name => '$lhs', type => ['Scalar'] }, { name => '$rhs', type => ['Scalar'] }], returns => ['Scalar'] },
        ],
        'prefix -' => [
            { attributes => { equiv => '!', prefix => 1 }, params => [{ name => '$x', type => ['Num'] }], returns => ['Num'] },
        ],
        'prefix +' => [
            { attributes => { equiv => '!', prefix => 1 }, params => [{ name => '$x', type => ['Num'] }], returns => ['Num'] },
        ],
        'prefix !' => [
            { attributes => { assoc => 'right', prefix => 1, tighter => '=~' }, params => [{ name => '$x', type => ['Any'] }], returns => ['Boolean'] },
        ],
        'prefix not' => [
            { attributes => { assoc => 'right', prefix => 1, tighter => 'and' }, params => [{ name => '$x', type => ['Any'] }], returns => ['Boolean'] },
        ],
        'prefix ~' => [
            { attributes => { equiv => '!', prefix => 1 }, params => [{ name => '$x', type => ['Int'] }], returns => ['Int'] },
            { attributes => { equiv => '!', prefix => 1 }, params => [{ name => '$x', type => ['Str'] }], returns => ['Str'] },
        ],
        'prefix ~.' => [
            { attributes => { equiv => '!', prefix => 1 }, params => [{ name => '$x', type => ['Str'] }], returns => ['Str'] },
        ],
        'prefix \\' => [
            { attributes => { equiv => '!', prefix => 1 }, params => [{ name => '@l', type => ['List'] }], returns => ['List'] },
            { attributes => { prefix => 1 }, params => [{ name => '$x', type => ['Any'] }], returns => ['Ref'] },
        ],
        'prefix -r' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -w' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -x' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -o' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -R' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -W' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -X' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -O' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -e' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -z' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -s' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Int', 'Undef'] },
        ],
        'prefix -f' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -d' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -l' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -p' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -S' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -b' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -c' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -t' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '*STDIN', name => '*fh', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -u' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -g' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -k' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -T' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -B' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Boolean', 'Undef'] },
        ],
        'prefix -M' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Num', 'Undef'] },
        ],
        'prefix -A' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Num', 'Undef'] },
        ],
        'prefix -C' => [
            { attributes => { equiv => 'defined', prefix => 1 }, params => [{ default => '$_', name => '*file', type => ['Str', 'Glob'] }], returns => ['Num', 'Undef'] },
        ],
        'prefix ++' => [
            { attributes => { assoc => 'nonassoc', prefix => 1, tighter => '**' }, params => [{ name => '\\$x', type => ['Int'] }], returns => ['Int', 'Inf'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['Num'] }], returns => ['Num', 'Inf'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['Inf'] }], returns => ['Inf'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['NaN'] }], returns => ['NaN'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['Str'] }], returns => ['Str'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['DualVar'] }], returns => ['Num', 'Inf', 'NaN'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['Scalar'] }], returns => ['Int', 'Inf'] },
        ],
        'prefix --' => [
            { attributes => { equiv => '++', prefix => 1 }, params => [{ name => '\\$x', type => ['Int'] }], returns => ['Int', 'Inf'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['Num'] }], returns => ['Num', 'Inf'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['Inf'] }], returns => ['Inf'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['NaN'] }], returns => ['NaN'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['Str', 'DualVar'] }], returns => ['Num', 'Inf', 'NaN'] },
            { attributes => { prefix => 1 }, params => [{ name => '\\$x', type => ['Scalar'] }], returns => ['Int', 'Inf'] },
        ],
        'postfix ++' => [
            { attributes => { equiv => '++', postfix => 1 }, params => [{ name => '\\$x', type => ['Undef'] }], returns => ['Int'] },
            { attributes => { postfix => 1 }, params => [{ name => '\\$x', type => ['Scalar'] }], returns => ['Scalar'] },
        ],
        'postfix --' => [
            { attributes => { equiv => '++', postfix => 1 }, params => [{ name => '\\$x', type => ['Scalar'] }], returns => ['Scalar'] },
        ],
        'infix ->' => [
            { attributes => { assoc => 'left', infix => 'ARROW', tighter => '++' }, params => [{ name => '$x', type => ['Ref', 'Str'] }, { name => '$y', type => ['CodeRef', 'Str'] }], returns => ['List'] },
        ],
    );

    # The operators' levels, tightest first.
    my @LEVELS = (
        [{ assoc => 'left', fixity => 'infix', name => '->' }],
        [{ assoc => 'nonassoc', fixity => 'prefix', name => '++' }, { assoc => 'nonassoc', fixity => 'prefix', name => '--' }, { assoc => 'nonassoc', fixity => 'postfix', name => '++' }, { assoc => 'nonassoc', fixity => 'postfix', name => '--' }],
        [{ assoc => 'right', fixity => 'infix', name => '**' }],
        [{ assoc => 'right', fixity => 'prefix', name => '-' }, { assoc => 'right', fixity => 'prefix', name => '+' }, { assoc => 'right', fixity => 'prefix', name => '!' }, { assoc => 'right', fixity => 'prefix', name => '~' }, { assoc => 'right', fixity => 'prefix', name => '~.' }, { assoc => 'right', fixity => 'prefix', name => '\\' }],
        [{ assoc => 'left', fixity => 'infix', name => '=~' }, { assoc => 'left', fixity => 'infix', name => '!~' }],
        [{ assoc => 'left', fixity => 'infix', name => '*' }, { assoc => 'left', fixity => 'infix', name => '/' }, { assoc => 'left', fixity => 'infix', name => '%' }, { assoc => 'left', fixity => 'infix', name => 'x' }],
        [{ assoc => 'left', fixity => 'infix', name => '+' }, { assoc => 'left', fixity => 'infix', name => '-' }, { assoc => 'left', fixity => 'infix', name => '.' }],
        [{ assoc => 'left', fixity => 'infix', name => '<<' }, { assoc => 'left', fixity => 'infix', name => '>>' }],
        [{ assoc => 'chained', fixity => 'infix', name => '<' }, { assoc => 'chained', fixity => 'infix', name => '>' }, { assoc => 'chained', fixity => 'infix', name => '<=' }, { assoc => 'chained', fixity => 'infix', name => '>=' }, { assoc => 'chained', fixity => 'infix', name => 'lt' }, { assoc => 'chained', fixity => 'infix', name => 'gt' }, { assoc => 'chained', fixity => 'infix', name => 'le' }, { assoc => 'chained', fixity => 'infix', name => 'ge' }, { assoc => 'nonassoc', fixity => 'infix', name => 'isa' }],
        [{ assoc => 'chain_na', fixity => 'infix', name => '==' }, { assoc => 'chain_na', fixity => 'infix', name => '!=' }, { assoc => 'nonassoc', fixity => 'infix', name => '<=>' }, { assoc => 'chain_na', fixity => 'infix', name => 'eq' }, { assoc => 'chain_na', fixity => 'infix', name => 'ne' }, { assoc => 'nonassoc', fixity => 'infix', name => 'cmp' }, { assoc => 'nonassoc', fixity => 'infix', name => '~~' }],
        [{ assoc => 'left', fixity => 'infix', name => '&' }, { assoc => 'left', fixity => 'infix', name => '&.' }],
        [{ assoc => 'left', fixity => 'infix', name => '|' }, { assoc => 'left', fixity => 'infix', name => '^' }, { assoc => 'left', fixity => 'infix', name => '|.' }, { assoc => 'left', fixity => 'infix', name => '^.' }],
        [{ assoc => 'left', fixity => 'infix', name => '&&' }],
        [{ assoc => 'left', fixity => 'infix', name => '||' }, { assoc => 'left', fixity => 'infix', name => '//' }, { assoc => 'left', fixity => 'infix', name => '^^' }],
        [{ assoc => 'nonassoc', fixity => 'infix', name => '..' }, { assoc => 'nonassoc', fixity => 'infix', name => '...' }],
        [{ assoc => 'right', fixity => 'infix', name => '=' }, { assoc => 'right', fixity => 'infix', name => '+=' }, { assoc => 'right', fixity => 'infix', name => '-=' }, { assoc => 'right', fixity => 'infix', name => '*=' }, { assoc => 'right', fixity => 'infix', name => '/=' }, { assoc => 'right', fixity => 'infix', name => '**=' }, { assoc => 'right', fixity => 'infix', name => '%=' }, { assoc => 'right', fixity => 'infix', name => '.=' }, { assoc => 'right', fixity => 'infix', name => 'x=' }, { assoc => 'right', fixity => 'infix', name => '&=' }, { assoc => 'right', fixity => 'infix', name => '|=' }, { assoc => 'right', fixity => 'infix', name => '^=' }, { assoc => 'right', fixity => 'infix', name => '<<=' }, { assoc => 'right', fixity => 'infix', name => '>>=' }, { assoc => 'right', fixity => 'infix', name => '&.=' }, { assoc => 'right', fixity => 'infix', name => '|.=' }, { assoc => 'right', fixity => 'infix', name => '^.=' }, { assoc => 'right', fixity => 'infix', name => '&&=' }, { assoc => 'right', fixity => 'infix', name => '||=' }, { assoc => 'right', fixity => 'infix', name => '//=' }, { assoc => 'right', fixity => 'infix', name => '^^=' }],
        [{ assoc => 'left', fixity => 'infix', name => ',' }, { assoc => 'left', fixity => 'infix', name => '=>' }],
        [{ assoc => 'right', fixity => 'prefix', name => 'not' }],
        [{ assoc => 'left', fixity => 'infix', name => 'and' }],
        [{ assoc => 'left', fixity => 'infix', name => 'or' }, { assoc => 'left', fixity => 'infix', name => 'xor' }],
    );

    # declared($name) -> the declarations of a builtin, or of an operator of that
    # fixity ('infix', 'prefix', 'postfix'); undef when CORE.tpm has none.
    sub declared ( $name, $fixity = 'named' ) { return $DECLARED{"$fixity $name"} }

    sub levels () { return \@LEVELS }
}

1;
