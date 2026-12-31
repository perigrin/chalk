# ABOUTME: Guards the static out-of-bounds / missing-key Subscript repr inference (019f2e25).
# ABOUTME: An OOB array read / absent hash key is typed :Undef (yields undef), not :Int (yields 0).

use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

use Chalk::IR::Loader;

my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";

# Produce the B::SoN JSON for a snippet, load it, and return the repr of the
# (single) Subscript node in main::corpus_case.
sub subscript_repr ($body) {
    my $src = "package main;\nsub corpus_case { $body }\nprint corpus_case();\n";
    my ($fh, $tmp) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    my $json = qx($PERL -I$SON -MO=SoN,sereal,package=main $tmp 2>/dev/null);
    return undef unless $json =~ /\S/;
    my $graphs = Chalk::IR::Loader->load($json);
    my $mop = (values %$graphs)[0]->mop;
    my $g = $graphs->{'main::corpus_case'} or return undef;
    my ($sub) = grep { $_->operation eq 'Subscript' } $g->nodes->@*;
    return $sub ? ($sub->stamp_name || '<undef>') : '<no Subscript>';
}

subtest 'an out-of-bounds array read is typed :Undef (R9)' => sub {
    # $a[9] on a 3-element array is statically OOB -> perl undef. The Subscript
    # is typed Undef, not Int (which the backend prints as 0 -- a silent
    # miscompile). Undef is the TYPE; Slot, which this once asserted, is only
    # its encoding and not a lattice member (3396682a).
    is(subscript_repr('my @a = (1, 2, 3); $a[9]'), 'Undef',
        'OOB index 9 over a 3-element literal array -> Undef');
};

subtest 'a missing-key hash lookup is typed :Undef (R10)' => sub {
    is(subscript_repr('my %h = (a => 1, b => 2); $h{z}'), 'Undef',
        'absent key "z" over {a,b} -> Undef');
};

subtest 'an in-bounds array read stays :Int (teeth)' => sub {
    # The static-miss rule must NOT fire on a valid access: $a[1] is in bounds,
    # so it keeps the element repr. Bilateral coverage: a wrong static-miss
    # check that stamped everything Undef would break every valid read.
    is(subscript_repr('my @a = (1, 2, 3); $a[1]'), 'Int',
        'in-bounds index 1 keeps the element repr Int');
};

subtest 'a present-key hash lookup is no :Undef (teeth)' => sub {
    is(subscript_repr('my %h = (a => 1, b => 2); $h{a}'), 'Maybe[Int]',
        'present key "a": the element, or undef for all the type says');
};

subtest 'a negative in-range index is a HIT, no :Undef (teeth)' => sub {
    # $a[-1] on a 3-element array is perl's last element (a HIT), NOT a miss.
    # The static-miss rule must only fire for idx < -len, so a negative in-range
    # index may give the element -- else a valid from-the-end read would
    # wrongly be typed Undef. NOTE: the negative-index VALUE lowering
    # (from-the-end adjustment) is a separate backend gap (filed) -- this asserts
    # only the type: the flow analysis counts positions from the start, so one
    # from the end may be there or not.
    is(subscript_repr('my @a = (1, 2, 3); $a[-1]'), 'Maybe[Int]',
        'index -1: the element, or undef for all the type says; never Undef alone');
};

subtest 'a negative out-of-range index is a MISS, undef in its type (teeth)' => sub {
    # $a[-5] on a 3-element array is past the start -> perl undef.
    is(subscript_repr('my @a = (1, 2, 3); $a[-5]'), 'Maybe[Int]',
        'index -5: undef is in the type');
};

subtest 'a flattened array container is NOT statically decided a MISS (teeth)' => sub {
    # (@x, 99) is list-flattening: B::SoN represents @x as a nested ArrayRef in
    # ONE input slot, so a static length over the outer inputs is WRONG. $a[3]
    # here is a HIT (99), not a miss. The static-miss rule must NOT stamp Undef,
    # or a valid read miscompiles to undef. (The container's element repr is not
    # inferable through the flattening either, so it stays untyped -- an honest
    # GAP, exactly as before the R9/R10 change; the point is it is NOT Undef.)
    isnt(subscript_repr('my @x = (10,20,30); my @a = (@x, 99); $a[3]'), 'Undef',
        'flattened (@x, 99)[3] is a HIT, NOT statically a miss -> not Undef');
};

subtest 'a flattened hash container is NOT statically decided a MISS (teeth)' => sub {
    # (%base, b => 2) flattens %base into one input slot, corrupting the
    # even/odd key parity -- a static key scan would falsely miss present keys.
    isnt(subscript_repr('my %base = (a => 1); my %h = (%base, b => 2); $h{a}'), 'Undef',
        'flattened (%base, b=>2){a} is a HIT, NOT statically a miss -> not Undef');
};

done_testing();
