# ABOUTME: A method call is emitted at the ABI type and unboxed to the node's repr.
# ABOUTME: Calling at the narrower type reads the callee's %Slot as a raw i64.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::Test::Temp;
use Chalk::IR::Loader;
use Chalk::Target::LLVM;

# THE CONTRACT, already stated at Context.pm:7881 before this test existed:
# "THE CALL IS AT THE ABI; THE NODE MAY KNOW MORE. When the vtable declares
# Scalar the callee returns %Slot, but this node's repr may have been refined
# to something narrower -- Int <: Scalar. ... The refinement is honoured at the
# boundary, not by calling at the narrower type: the callee has ONE emitted
# body at ONE machine type."
#
# The unbox arm implementing that was unreachable: $result_repr was the NODE's
# repr, so `$result_repr eq 'Scalar'` was false exactly when the callee did
# return a %Slot, and the fn-ptr cast named `i64 (i8*)` for a `%Slot (i8*)`
# function.
#
# TWO EARLIER ATTEMPTS FAILED HERE, both by changing the CALLEE to match the
# node -- narrowing the vtable entry, then the metaobject. Both emitted
# 4622382067542392832 for perl's 11: 11.0's bits read as an i64. This asserts
# the VALUE, not merely that a module lowers, because that is the only check
# that separated a fix from a miscompile.

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
my ( $src, $file ) = Chalk::Test::Temp->file('.pl');
print $src <<'PERL';
use v5.42;
use experimental 'class';
class Counter { field $n :param = 0; method inc { $n = $n + 1 } method val { $n } }
my $c = Counter->new( n => 10 );
$c->inc;
print $c->val, "\n";
PERL
close $src;
my $wire = qx($^X -I$SON -MO=-q,SoN,sereal,not_package=SoN $file 2>/dev/null);

my $graphs = Chalk::IR::Loader->load($wire);
my $driver = $graphs->{'main::__PROGRAM__'} or die 'no driver', "\n";
my $mop    = $driver->mop                   or die 'no mop', "\n";
my ($ret)  = $driver->returns->@*;

subtest 'the disagreement this exercises is real' => sub {
    my ($counter) = grep { $_->name eq 'Counter' } $mop->classes;
    ok $counter, 'class Counter present' or return;
    my ($val) = grep { $_->name eq 'val' } $counter->methods;
    is +($val ? $val->return_type : undef), 'Scalar',
        'the metaobject declares val returns Scalar';

    my ($call) = grep {
        $_->operation eq 'Call'
            && ($_->can('dispatch_kind') ? ($_->dispatch_kind // '') : '') eq 'method'
            && ($_->name // '') eq 'val'
    } $driver->nodes->@*;
    is +($call ? $call->stamp_name : undef), 'Num',
        'the call site node was narrowed to Num (a whole number plus one may be Inf)';
};

my $ll = eval { Chalk::Target::LLVM->lower($ret, program_mode => 1, mop => $mop) };
my $err = $@;

subtest 'it lowers' => sub {
    ok defined $ll, 'lower() returned' or diag "died: $err";
};

subtest 'the call is emitted at the ABI type, not the node type' => sub {
    plan skip_all => 'did not lower' unless defined $ll;
    # (T2 calls a method through its wrapper, at %Slot, and reads the %Slot
    # by its tag where it is used: t2_slot_*)
    like $ll, qr/call %Slot \S+\(i8\* \S+\).*Call\(method\) val|call %Slot %v\d+\.f\(%Array\*/,
        'val is called at %Slot, the type its body returns';
    like $ll, qr/extractvalue %Slot .*Call\(method\) val: Slot payload|call (?:i64|double|%Str) \@t2_slot_/,
        'and the payload is unboxed at the call site';
};

subtest 'it runs and agrees with perl' => sub {
    plan skip_all => 'did not lower' unless defined $ll;
    my $f = ($ENV{TMPDIR} // '/tmp') . "/chalk-abi-$$.ll";
    open my $fh, '>', $f or die $!;
    binmode $fh, ':utf8';
    print $fh $ll;
    close $fh;
    my $out = qx{$LLI $f 2>&1};
    my $rc  = $? >> 8;
    unlink $f;
    is $rc,  0,      'lli exits 0' or diag $out;
    is $out, "11\n", 'prints 11 -- NOT 4622382067542392832 (11.0 read as i64)';
};

done_testing;
