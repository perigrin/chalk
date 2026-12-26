# ABOUTME: T2's schedule gives each floating node the latest point it may stand at, and says which are made early:
# ABOUTME: before all its uses, and for a read where the memory version it names is still the current one.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::IR::Loader ();
use Chalk::Target::LLVM::Schedule ();

# of($src) -> (the schedule of main::f, its nodes)
sub of ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; no warnings; $src";
    close $fh;
    my $wire  = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my @nodes = Chalk::IR::Loader->load($wire)->{'main::f'}->component;
    return ( Chalk::Target::LLVM::Schedule->new( nodes => \@nodes ), @nodes );
}
sub reads ( $kind, @n ) { return grep { $_->operation eq 'Subscript' && $_->kind eq $kind && $_->mem_in && !$_->is_pinned } @n }

{
    my ( $s, @n ) = of('my %h = (a => 1); sub g () { $h{a} = 2 } sub f () { my $x = $h{a}; g(); return $x . $h{a} } print f();');
    my ($call) = grep { $_->operation eq 'Call' && $_->is_pinned } @n;
    my @r = reads( 'hash', @n );
    is scalar(@r), 2, 'a read on each side of a call: two reads';
    my ($before) = grep { refaddr( $_->mem_in ) != refaddr($call) } @r;
    my ($after)  = grep { refaddr( $_->mem_in ) == refaddr($call) } @r;
    ok $s->dominates( $s->place($before), $call ) && refaddr( $s->place($before) ) != refaddr($call), 'the first stands before the call, though its use is after';
    ok $s->dominates( $call, $s->place($after) ), 'the second after it';
    is_deeply [ $s->problems ], [], 'and both have a place';
}
{
    my ( $s, @n ) = of('my %h = (a => 1); sub g () { 1 } sub f ($c) { my $x = 0; if ($c) { $x = 1 + $h{a}; g() } return $x } print f(1);');
    my ($r) = reads( 'hash', @n );
    my ($if) = grep { $_->operation eq 'If' } @n;
    ok $r && $if, 'a read in an arm of a branch' and do {
        ok $s->dominates( $if, $s->place($r) ) && refaddr( $s->place($r) ) != refaddr($if), 'stands in the arm, not before the branch';
    };
    is_deeply [ $s->problems ], [], 'and has a place';
}
{
    my ( $s, @n ) = of('my %h = (a => 1); sub f () { my $n = 0; for my $i (1 .. 3) { $n += $h{a}; $h{a} = $n } return $n } print f();');
    my ($loop) = grep { $_->operation eq 'Loop' } @n;
    my ($r)    = reads( 'hash', @n );
    ok $r && $s->dominates( $loop, $s->place($r) ), 'a read a loop stores over is made each pass';
    is_deeply [ $s->problems ], [], 'and has a place';
}
# A CHOICE STANDS WHERE ITS ARMS MAY READ: used only after the store that
# follows an arm's version, it is made before the store, and the arm with it --
# never the arm alone, where perl may not read it.
{
    my ( $s, @n ) = of('sub g ($r) { $r->{a} = 2 } sub f ($c, $r) { return join ",", ($c ? $r->@* : ()), g({}) } print f(0, 0);');
    my ($choice) = grep { $_->operation eq 'TernaryExpr' } @n;
    my ($r)      = grep { $_->operation eq 'PostfixDeref' && !$_->is_pinned } @n;
    my ($call)   = grep { $_->operation eq 'Call' && $_->is_pinned } @n;
    ok $choice && $r && $call, 'a read in an arm of a choice' and do {
        ok !$s->dominates( $call, $s->place($choice) ), 'the choice is made before the call its value is used after';
        is refaddr( $s->place($r) ), refaddr( $s->place($choice) ), 'and its arm there with it';
    };
    is_deeply [ map { $_->[1] } $s->problems ], [], 'and both have a place';
}

# A choice's CONDITION is no arm: perl always makes it.
{
    my ( $s, @n ) = of('sub g ($b) { die if $b->{x}; $b->{fn}{d} } sub f ($b, $l) { local $b->{fn}{d} = 5; local $b->{fn}{p} = $l->{pass}; return g($b) } print f({}, { pass => 7 });');
    my ($c) = grep { $_->operation eq 'Exists' && !$_->is_pinned && $_->consumers->@* } @n;
    ok $c, 'a choice whose condition reads through a reference';
    is_deeply [ map { $_->[1] } $s->problems ], [], 'made before the choice: a legal place';
}

# A CHOICE ONE ARM OF WHICH IS PINNED IN A BRANCH (`$x // g()`: the call is made
# on one way only) is known where the branch's ways meet.
{
    my ( $s, @n ) = of('my %h; sub g () { $h{x}++ } sub f ($r) { my $m = $r->{a} // g(); return 1 if $m->{b}; return $m } print f({});');
    my ($d) = grep { $_->operation eq 'DefinedOr' && blessed( $_->inputs->[1] ) && $_->inputs->[1]->operation eq 'Call' } @n;
    ok $d, 'a // whose arm is a call' and do {
        is $s->early($d)->operation, 'Region', 'stands from where the ways meet';
        ok $s->dominates( $s->early($d), $s->place($d) ), 'and before its use';
    };
    is_deeply [ map { $_->[1] } $s->problems ], [], 'a legal place';
}
# A CHOICE THAT STANDS ITSELF IN AN ARM, beside what its own arms read there.
{
    my ( $s, @n ) = of(q{sub g ($r) { $r->{l} } sub f ($r, $k, $n) { return $k eq "x" && ( !g($r)->@* || $n ) } print f({ l => [] }, "x", 1);});
    ok scalar( grep { $_->operation eq 'Or' } @n ), 'a || in an arm of a branch';
    is_deeply [ map { $_->[1] } $s->problems ], [], 'a legal place';
}
# A read of a hash that is no reference cannot die: made where its version is
# current, though that is outside the branch it is used in.
{
    my ( $s, @n ) = of('my %h; sub g () { $h{x}++ } sub f (%o) { my $v = $o{a}; for my $i (1, 2) { g(); return $v if $i == 2 } } print f(a => 1);');
    is_deeply [ map { $_->[1] } $s->problems ], [], 'a hash parameter read before a loop, used in it';
}

# WHAT FOLLOWS A LOOP is under no branch by the loop's way out: perl looks up
# push's array before the map that makes the value. (Under an if it is.)
{
    my ($s) = of('sub f ($r) { push $r->{e}->@*, { map { ( $_ => 1 ) } keys $r->{m}->%* }; return 1 } print f({ m => { a => 1 } });');
    is_deeply [ map { $_->[1] } $s->problems ], [], 'a dereference before a loop, used after it';
}
{
    my ( $s, @n ) = of('sub f ($c, @a) { my $x = 0; for my $i (@a) { $x++ } print "c" if $c; return $x } print f(1, 2);');
    my %by = map { ( $_ => [] ) } qw(loop if);
    push $by{ $_->inputs->[0]->inputs->[0]->operation eq 'Loop' ? 'loop' : 'if' }->@*, $s->is_skippable($_) for grep { $_->operation eq 'Proj' } @n;
    is join( ' ', sort $by{loop}->@* ), '0 1', "a loop's body may not run, what follows the loop does";
    is join( ' ', $by{if}->@* ), '1 1', 'neither arm of an if is sure to run';
}

# AN ITEM OF A LIST cannot die: a loop's own, read in a loop inside it.
{
    my ($s) = of('sub f ($w, @p) { my @w = grep { blessed($_) } $w->@*; return 0 if grep { my $in = $_; !grep { refaddr( $_->{end} ) == refaddr($in) } @p } @w; return 1 } my $o = bless {}, "K"; print f([$o], { end => $o });');
    is_deeply [ map { $_->[1] } $s->problems ], [], "an outer loop's item, read in an inner loop";
}

# THE WAY A DIE TAKES is part of the graph: what only it uses past a call (a
# `local`'s restore) is a use, though no Return reaches it.
{
    my ( $s, @n ) = of('sub g ($r) { die if $r->{x}; 1 } sub f ($r) { local $r->{d} = 5; g($r); for my $i (1, 2) { $r->{e}++ } return 0 } print f({});');
    my ($saved) = grep { $_->operation eq 'Exists' && !$_->is_pinned } @n;
    my ($call)  = grep { $_->operation eq 'Call' && $_->is_pinned } @n;
    ok $saved && $call, 'a local, and a call that may die under it';
    ok scalar( grep { $_->[0]->operation eq 'ElemRestore' && $_->[0]->control_in->operation eq 'Exc' } $s->uses($saved) ),
        'the restore on the die way is a use of what it saved';
    is_deeply [ map { $_->[1] } $s->problems ], [], 'a legal place';
}
# WHAT IS MADE EARLY: only a read whose version is current no more where its
# value is wanted, just before the store. The rest wait for their first use.
# early($s, @nodes) -> "Kind@Point" for each value made before what wants it.
sub early ( $s, @n ) {
    my %point = map { ( refaddr($_) => $_ ) } @n;
    my %at;
    for my $due ( $s->made_early->@* ) {
        for my $p ( keys %$due ) { $at{ $_->operation . '@' . $point{$p}->operation }++ for $due->{$p}->@* }
    }
    return join ' ', map { "$_ x$at{$_}" } sort keys %at;
}
is early( of('my %h = (a => 1); sub g () { $h{a} = 2 } sub f () { my $x = $h{a}; g(); return $x . $h{a} } print f();') ), 'Subscript@Start x1',
    'a read used past a store is made before it, one after the store waits';
is early( of('my %h = (a => 1); sub f ($c) { my $x = $h{a}; return $c ? $x : 0 } print f(1);') ), '', 'nothing is made early where nothing stores';
is early( of('sub g ($r) { $r->{a} = 2 } sub f ($r) { my ($x, $y) = @$r; g({}); return "$x$y" } print f([1, 2]);') ), 'Assign@HashLiteral x1',
    'a list bound with no store, read past one, is bound before it';

is_deeply [ map { $_->[1] } ( of('sub g ($r) { $r->{a} = 2 } sub f ($c, $r) { return join ",", ($c ? $r->@* : ()), g({}) } print f(0, 0);') )[0]->unplaced ], [],
    'a choice whose arm reads has a place, its arm with it';

# (a graph that is wrong, as B::SoN's was for `if (A) { g() } elsif (B) { h() } else { die }`: refused, not run again)
{
    my ( undef, @n ) = of('sub g { 1 } sub f ($c) { my $x = 0; if ($c) { $x = g() } return $x } print f(1);');
    is_deeply [ Chalk::Target::LLVM::Schedule->new( nodes => \@n )->unplaced ], [], 'a call merged past its arm has a place';
    my ($call) = grep { $_->operation eq 'Call' } @n;
    my ($ret)  = grep { $_->operation eq 'Return' } @n;
    $ret->inputs->[0] = $call;
    $call->add_consumer($ret);
    is_deeply [ map { refaddr( $_->[0] ) } Chalk::Target::LLVM::Schedule->new( nodes => \@n )->unplaced ], [ refaddr($call) ],
        'one returned where the other way does not make it has none';
}


done_testing;
