# ABOUTME: T2's first pass (in shadow: it lowers nothing yet): a `?:`, `&&`, `||` or `//` one arm of which may die, or is
# ABOUTME: made on one way of a branch, is that branch and a merge; one whose arms are only values stays a value.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::IR::Loader ();
use Chalk::Target::LLVM::Schedule ();
use Chalk::Target::LLVM::Choices ();

# of($src) -> [ifs before, ifs after, choices left], the schedule after, its nodes
sub of ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; no warnings; $src";
    close $fh;
    my $wire = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my @n    = Chalk::IR::Loader->load($wire)->{'main::f'}->component;
    my @m    = Chalk::Target::LLVM::Choices->new( nodes => \@n )->branched;
    my $ifs  = sub (@x) { scalar grep { $_->operation eq 'If' } @x };
    my $left = grep { $_->_is_choice && !$_->is_pinned } @m;
    return ( [ $ifs->(@n), $ifs->(@m), $left ], Chalk::Target::LLVM::Schedule->new( nodes => \@m ), @m );
}
sub placed ( $s, $name ) { is_deeply [ map { $_->[1] } $s->problems ], [], "$name: every value has a place" }

# A LOOP'S ITEM THAT MAY BE MISSING is `exists $a[$i] ? ${ \$a[$i] } : $a[$i]`
# on the wire, one value: an arm reads through a reference, with no branch.
{
    my ( $got, $s, @n ) = of('sub f ($r) { my $n = 0; for my $x ($r->@*) { $n++ if $x->can("a") && $x } return $n } print f([]);');
    ok $got->[1] > $got->[0], 'an item that may be missing, read through its reference, is a branch';
    my @deref = grep { $_->operation eq 'PostfixDeref' && $_->sigil eq '$' && $s->uses($_) } @n;
    ok @deref > 0, 'the read through it' and do {
        is join( ' ', map { my $p = $s->place($_); $p->operation . $p->index } @deref ), join( ' ', ('Proj0') x @deref ), "stands in the true arm";
        my @up = map { map { $_->[0] } $s->uses($_) } @deref;
        is scalar( grep { my $u = $_; $u->operation ne 'Phi' || !grep { refaddr($_) == refaddr( $u->inputs->[0] ) } @deref } @up ), 0, 'whose way brings it to the merge';
    };
    placed( $s, 'a missing item' );
}
{
    my ($got) = of('sub f ($c, $d) { my $x = $c ? 1 : $d; return $x + 1 } print f(1, 2);');
    is "@$got", '0 0 1', 'a choice of values stays one';
}
# (B::SoN's own branches: no other is made)
for my $c (
    [ '?:',              '$c ? $r->{a} : 0',                         '1 1 0' ],
    [ '&&',              '$c && $r->{a}',                            '1 1 0' ],
    [ '||',              '$c || $r->{a}',                            '1 1 0' ],
    [ '//',              '$c // $r->{a}',                            '1 1 0' ],
    [ 'one in an arm',   '$c && ( $r->{b} ? $r->{a} : $r->{c} )',    '2 2 0' ],
    [ 'one in the test', '( $c && $r->{b} ) ? $r->{a} : 0',          '2 2 0' ],
    [ 'two side by side', '( $c ? $r->{b} : 0 ) + ( $c ? 0 : $r->{a} )', '2 2 0' ],
) {
    my ( $name, $src, $want ) = @$c;
    my ( $got, $s ) = of("sub f (\$c, \$r) { my \$x = $src; return \$x . 1 } print f(1, { a => 1 });");
    is "@$got", $want, $name;
    placed( $s, $name );
}
{    # B::SoN makes the calls on the ways of a branch, and the choice a value too
    my ( $got, $s ) = of('sub g ($n) { $n->{i} } sub f ($n, $t) { return map { "<$_>" } $t eq "T" ? g($n)->@[1, 2] : g($n)->@* } print f({ i => [1, 2, 3] }, "T");');
    is $got->[1], $got->[0], 'arms on the ways of a branch already: no other';
    is $got->[2], 0, 'and the choice is their merge';
    placed( $s, 'both arms call' );
}
{    # an arm that makes the hash it reads an element of
    my ( $got, $s, @n ) = of('sub g (@a) { scalar @a } sub f ($o, $n) { return g( 1, ( $o eq "C" ? $n->{f}{p} : () ) ) } print f("C", {});');
    is $got->[1], $got->[0], 'an arm that makes a hash: no other branch';
    my ($phi) = grep { $_->operation eq 'Phi' && !$_->memory } @n;
    my ($false) = grep { $_->operation eq 'Proj' && $_->index == 1 } @n;
    is join( ' ', map { ( $s->dominates( $false, $phi->region->inputs->[$_] ) ? 'false:' : 'true:' ) . $phi->inputs->[$_]->operation } 0 .. $phi->inputs->$#* ),
        'true:Subscript false:ArrayLiteral', 'the element comes by the true way, the empty list by the false';
    placed( $s, 'one arm stores' );
}
{
    my ( $got, $s ) = of('sub f ($r) { my $n = 0; while ( $r && $r->{n} ) { $r = $r->{n}; $n++ } return $n } print f({ n => { n => 0 } });');
    is $got->[2], 0, "a loop's condition";
    placed( $s, 'while (a && b)' );
}

# A CHOICE IN ANOTHER'S ARM has its own branch, which is not the outer one's.
{
    my ( $got, $s, @n ) = of('sub f ($r) { my $f = $r->{f} // []; return ref($f) ? "ref" : "plain $f" } print f( { f => "s" } );');
    my ($default) = grep { $_->operation eq 'ArrayLiteral' } @n;
    is join( ' ', map { $_->operation } map { $_->inputs->@* } grep { $_->operation eq 'Phi' && !$_->memory && grep { refaddr($_) == refaddr($default) } $_->inputs->@* } @n ),
        'Subscript ArrayLiteral', 'the // is the merge of its branch';
    is scalar( grep { $_->operation eq 'Phi' && !$_->memory && grep { $_->operation eq 'Constant' } $_->inputs->@* } @n ), 0, 'the ?: whose arm reads it is not';
}

done_testing;
