# ABOUTME: T2's first pass: a `?:`, `&&`, `||` or `//` is a branch and a merge -- B::SoN's own branch where it made
# ABOUTME: one -- but where it picks a variable, not a value.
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
sub of ( $src, $sub = 'main::f' ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; no warnings; $src";
    close $fh;
    my $wire = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my @n    = Chalk::IR::Loader->load($wire)->{$sub}->component;
    my @m    = Chalk::Target::LLVM::Choices->new( nodes => \@n )->branched;
    my $ifs  = sub (@x) { scalar grep { $_->operation eq 'If' } @x };
    my $left = grep { $_->_is_choice && !( $_->operation eq "TernaryExpr" && $_->is_alias_guard ) } @m;
    return ( [ $ifs->(@n), $ifs->(@m), $left ], Chalk::Target::LLVM::Schedule->new( nodes => \@m ), @m );
}
sub placed ( $s, $name, @n ) {
    is_deeply [ map { $_->[1] } $s->problems ], [], "$name: every value has a place";
    # (each value a node uses knows it does, whatever control it stands on now
    # -- but a Coerce, which the loader puts between the two)
    is_deeply [ map { my $n = $_; map { $n->operation . ' of ' . $_->operation } grep { my $v = $_; blessed($v) && $v->operation ne 'Coerce' && !grep { refaddr($_) == refaddr($n) } $v->consumers->@* } $n->inputs->@* } @n ], [], "$name: each use is known to what it uses";
    # (each value of a merge says which arm it comes by)
    is scalar( grep { $_->operation eq 'Phi' && !$_->memory && $_->region->operation eq 'Region' && !grep { blessed($_) } ( $_->predecessors // [] )->@* } @n ), 0, "$name: each merge says its arms" if @n;
}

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
    my ( $got, $s ) = of('sub f ($c, $d) { my $x = $c ? 1 : $d; return $x + 1 } print f(1, 2);');
    is "@$got", '0 1 0', 'a choice of values';
    placed( $s, 'a choice of values' );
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
    is $got->[1], $got->[0] + 1, 'an arm that makes a hash: its // is a branch, and no other';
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

# (a call after the choice, which may change what its arm reads: the branch is before it)
for my $src (
    'sub g { 1 } sub f ($r, $c) { return join( "|", g(), ( $c ? join( ",", @$r ) : () ), g() ) } print f([1], 1);',
    'use feature "class"; class C { field $r; method g { 1 } method f { return join( "|", $self->g, ( $r ? join( ",", @$r ) : () ), $self->g ) } } print C->new->f;',
) {
    my ( $got, $s, @n ) = of( $src, $src =~ /class C/ ? 'C::f' : 'main::f' );
    my ($read) = grep { $_->operation eq 'PostfixDeref' } @n;
    my ($last) = grep { $_->operation eq 'Return' } @n;
    my ($if)   = grep { $_->operation eq 'If' } @n;
    is $if ? refaddr( $s->version($if) // 0 ) : 'no branch', refaddr( $read->memory_operand ), 'a branch stands where what its arm reads is current: ' . ( $src =~ /class C/ ? 'a field' : 'a parameter' );
    placed( $s, 'an arm read before a call' );
}

# (a statement that prints a call's value and stands on that call: it stands on the merge now, and prints the call's value still)
{
    my ( $got, $s, @n ) = of('my @x = (1, 2); sub c { $x[1] = 9; "c" } sub f { print($x[1], c(), "\n") } f();');
    placed( $s, 'a print moved off its call', @n );
}
# (a field picked into a loop's list: a field has no sigil on the wire, and is a scalar unless stamped an array or a hash)
{
    my ( $got, $s, @n ) = of( 'use feature "class"; class C { field $a = 1; field @b = (2); method f ($c) { my $o = ""; for my $x ( 0, ( $c ? $a : $c ) ) { $o .= $x } return $o } } print C->new->f(1);', 'C::f' );
    placed( $s, 'a field picked', @n );
}
# (choices side by side and one in another's arm)
{
    my ( $got, $s, @n ) = of('sub f ($c, $d, $r) { return join "|", ( $c ? 1 : 2 ), ( $d ? 3 : 4 ), ( ( $c ? $d : 0 ) ? 5 : ( $d ? $r->{a} : 6 ) ), ( $r->{b} // $r->{c} // "" ) } print f(1, 0, {});');
    is $got->[2], 0, 'choices side by side, in a test and in an arm: all branches';
    placed( $s, 'side by side', @n );
}
# (one B::SoN pinned, a loop's item: its branch stands in its place, and what followed it follows the merge)
{
    my ( $got, $s, @n ) = of('sub f ($r) { my $o = ""; my @a = @$r; for my $x (@a) { $o .= $x; push @a, 9 if @a < 4 } return $o } print f([1, 2]);');
    is $got->[2], 0, 'a pinned choice of values is a branch';
    placed( $s, 'a pinned choice', @n );
}

# WHAT AN ARRAY MADE ONCE HOLDS is made once, though only a loop uses the array.
{
    my ( $got, $s, @n ) = of('sub f ($c) { my @s = ( $c // 5, 1 ); my $i = 0; while (@s) { pop @s; $i++ } return $i } print f(undef);');
    my ($loop) = grep { $_->operation eq 'Loop' } @n;
    my ($phi)  = grep { $_->operation eq 'Phi' && !$_->memory && $_->region->operation eq 'Region' } @n;
    ok $phi && $s->dominates( $phi->region, $loop ) && !$s->dominates( $loop, $phi->region ), 'a choice in a `my` array a loop empties is made before the loop';
    placed( $s, 'a choice in an array a loop empties' );
}

# A CHOICE IN ANOTHER'S ARM has its own branch, which is not the outer one's.
{
    my ( $got, $s, @n ) = of('sub f ($r) { my $f = $r->{f} // []; return ref($f) ? "ref" : "plain $f" } print f( { f => "s" } );');
    my ($default) = grep { $_->operation eq 'ArrayLiteral' } @n;
    is join( ' ', map { $_->operation } map { $_->inputs->@* } grep { $_->operation eq 'Phi' && !$_->memory && grep { refaddr($_) == refaddr($default) } $_->inputs->@* } @n ),
        'Subscript ArrayLiteral', 'the // is the merge of its branch';
    my ( $first, $then ) = map { my $k = $_; grep { $_->operation eq 'Phi' && !$_->memory && grep { $_->operation eq $k } $_->inputs->@* } @n } qw(ArrayLiteral Constant);
    ok $s->dominates( $first->region, $then->region->inputs->[0] ), 'the ?: that reads it is a merge of its own, past it';
    placed( $s, 'a // in a ?:' );
}

done_testing;
