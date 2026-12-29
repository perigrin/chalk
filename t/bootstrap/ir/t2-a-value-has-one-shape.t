# ABOUTME: T2's second pass: whether each value is a list to perl, and the LLVM type that holds it, are settled
# ABOUTME: for a whole graph before any of it is lowered, and kept on the node.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::IR::Loader ();
use Chalk::Target::LLVM ();
use Chalk::CodeGen::Harness::AuditProbe ();

# of($src) -> main::f's nodes, settled as T2 settles them
sub of ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; no warnings; $src";
    close $fh;
    my $wire = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $g    = Chalk::IR::Loader->load($wire)->{'main::f'};
    Chalk::IR::Analysis::Ranges::integer_intervals( $g->returns->@* );
    my $b = bless { fn => { args => {}, memo => {} } }, 'Chalk::Target::LLVM::Builder';
    $b->_branch_graph($g);
    $b->settle_types( $g->component );
    return grep { !( $_->operation eq 'Phi' && $_->memory ) } $g->component;
}
sub types ( $op, @n ) { return join ' ', sort map { $_->shape('type') } grep { $_->operation eq $op } @n }

{
    my @n = of('sub f ($r, $c) { my $t = 0; for my $x ($r->@*) { $t += $x if $c } return $t } print f([1], 1);');
    is scalar( grep { !defined $_->shape('list') || !defined $_->shape('type') } @n ), 0, 'every value is settled';
}
# A LOOP'S MERGE is a way into itself: narrow while every way in is.
is types( 'Phi', of('sub f () { my $i = 0; while ($i < 10) { $i = $i + 1 } return $i } print f();') ), 'i64', 'a count from constants is an i64';
{
    # ($s + $t may pass IV_MAX, so $s is wide, and so $t, which takes $s on the next round)
    my $src = 'sub f () { my $s = 1; my $t = 1; for my $i (1 .. 95) { my $u = $s + $t; $t = $s; $s = $u } return $t } print f();';
    my @n = of($src);
    my @narrow = grep { my $p = $_; $p->operation eq 'Phi' && $p->shape('type') =~ /\A(?:i64|double)\z/ && grep { blessed($_) && $_->shape('type') =~ /\A%/ } $p->inputs->@* } @n;
    is scalar(@narrow), 0, 'no merge is narrower than a way into it';
    is types( 'Phi', @n ), '%Slot %Slot i64', 'what may pass an i64 is wide, and what takes it a round later; the count is not';
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; $src";
    close $fh;
    is Chalk::CodeGen::Harness::AuditProbe::run_probe($pl)->[0], 'SAME', "and the sum past an i64 is perl's";
}
# A BRANCH AFTER A CALL follows it, and uses no value of it: the call, an item
# of a hash's list, is still called for a list.
for my $src (
    'sub f { 7 } my %h = (b => 1, a => f()); print $h{b} // "u";',
    'sub f { return } my %h = (b => 1, a => f()); print exists $h{a} ? "e" : "n";',
    'sub f { (7, "c", 8) } my %h = (b => 1, a => f()); if ($h{c}) { print join ",", map { "$_$h{$_}" } sort keys %h }',
) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; no warnings; $src";
    close $fh;
    is Chalk::CodeGen::Harness::AuditProbe::run_probe($pl)->[0], 'SAME', $src;
}
# A REFUSAL IS AN ANSWER: kept, and given to each that asks.
{
    my ($c) = grep { $_->operation eq 'Constant' } of('sub f () { return 1 + $_[0] } print f(1);');
    my $b = bless { fn => { args => {} } }, 'Chalk::Target::LLVM::Builder';
    $c->set_shape( 'type', \"T2: no\n" );
    is eval { $b->type_of($c) } // $@, "T2: no\n", 'a refusal is given again' for 1 .. 2;
}

done_testing;
