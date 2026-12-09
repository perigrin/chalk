# ABOUTME: a T2 module defines only the runtime its program reaches (calls, references,
# ABOUTME: initializers, transitively), and runs as before: lli no longer compiles ~310 KB a probe.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);

use Chalk::Target::LLVM::Runtime;
use Chalk::CodeGen::Pipeline;
use Chalk::CodeGen::Harness::LLI;

# THE CLOSURE ITSELF, on a runtime of four entities: a vtable global whose
# initializer names a function, which calls another; one function nothing names.
{
    my $rt = join "\n",
        '%T = type { i8 }',
        'declare i8* @malloc(i64)',
        'declare i64 @write(i32, i8*, i64)',
        '; a comment that goes with @vt',
        '@vt = internal global [1 x i8*] [',
        '  i8* bitcast (void ()* @f to i8* )',
        ']',
        'define internal void @f() {',
        'entry:',
        '  call void @g()',
        '  ret void',
        '}',
        'define internal void @g() {',
        '  %p = call i8* @malloc(i64 1)',
        '  ret void',
        '}',
        '; dead',
        'define internal void @unused() {',
        '  call i64 @write(i32 1, i8* null, i64 0)',
        '  ret void',
        '}',
        'attributes #0 = { nounwind }';
    my $kept = Chalk::Target::LLVM::Runtime->new(text => $rt)->reached('  %x = load i8*, i8** @vt');
    like($kept, qr/^\@vt = /m,                 'a global the program names is kept');
    like($kept, qr/^define internal void \@f\(/m, 'a function its initializer names is kept');
    like($kept, qr/^define internal void \@g\(/m, 'a function that one calls is kept');
    like($kept, qr/^declare i8\* \@malloc/m,   'a declaration it calls is kept');
    unlike($kept, qr/\@unused/,                'a function nothing names is dropped');
    unlike($kept, qr/\@write/,                 'a declaration only the dropped one calls is dropped');
    unlike($kept, qr/; dead/,                  "a dropped function's comment goes with it");
    like($kept, qr/^%T = type/m,               'types are kept');
    like($kept, qr/^attributes #0/m,           'attribute groups are kept');
    like($kept, qr/^entry:$/m,                 "a kept function's labels are its own, not entities");
}

# THE REAL RUNTIME, through the pipeline: a program that prints defines no
# t2_each; one that calls each does. Both print what perl prints.
my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
my $LLI  = Chalk::CodeGen::Harness::LLI->lli;

sub ll_and_run ($src) {
    my ($sfh, $spath) = tempfile(SUFFIX => '.pl', UNLINK => 1);
    print {$sfh} $src;
    close $sfh;
    my $oracle = qx($PERL $spath 2>/dev/null);
    my $json = qx($PERL -I$SON -MO=SoN,json,not_package=SoN $spath 2>/dev/null);
    my $select = sub ($graphs, $mop) {
        my $g = $graphs->{'main::__PROGRAM__'} or return ();
        my $ret = $g->returns->[0] or return ();
        return ([ 'main::__PROGRAM__', $ret ]);
    };
    my ($units, undef, undef, $err) = Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    die "load: $err" if $err;
    die $units->[0]{err} // 'no unit' unless @$units && $units->[0]{ok};
    my ($lfh, $lpath) = tempfile(SUFFIX => '.ll', UNLINK => 1);
    binmode $lfh, ':utf8';
    print {$lfh} $units->[0]{ll};
    close $lfh;
    return ($units->[0]{ll}, $oracle, scalar qx($LLI $lpath 2>&1));
}

# (the closure's tests above have run: a skip here is the pipeline's alone)
SKIP: {
    skip "perl5-son not found at $SON", 5 unless -f "$SON/B/SoN.pm";
    skip "perl 5.44 not found at $PERL", 5 unless -x $PERL;
{
    my ($ll, $want, $got) = ll_and_run(qq{my \$x = 6 * 7;\nprint "x=\$x\\n";\n});
    unlike($ll, qr/^define internal %Array\* \@t2_each\(/m, 'a program that never calls each defines no t2_each');
    cmp_ok(length $ll, '<', 100_000, 'its module is far smaller than the whole runtime (' . length($ll) . ' bytes)');
    is($got, $want, 'and prints what perl prints');
}
{
    my ($ll, $want, $got) = ll_and_run(qq{my %h = (a => 1);\nmy \@x = each %h;\nprint "\$x[0]=\$x[1]\\n";\n});
    like($ll, qr/^define internal %Array\* \@t2_each\(/m, 'a program that calls each defines t2_each');
    is($got, $want, 'and prints what perl prints');
}
}

done_testing;
