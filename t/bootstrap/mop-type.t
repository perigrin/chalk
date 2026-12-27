# ABOUTME: A type is one object: over every pair of names, its subtype, join and meet are the
# ABOUTME: expected ones, and it freezes to what it is made from and thaws to itself.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Types;
use Chalk::MOP::Type;

my $T = 'Chalk::MOP::Type';
my @names = Chalk::Test::Types::names();
is( scalar @names, 51, 'the names of the lattice' );

my @wrong;
for my $row ( Chalk::Test::Types::table() ) {
    my ( $l, $r, $below, $join, $meet ) = @$row;
    my ( $L, $R ) = map { $T->named($_) } $l, $r;
    push @wrong, "$l <: $r"                         if ( $L->is_subtype($R) ? 1 : 0 ) != $below;
    push @wrong, "$l join $r: " . $L->join($R)->name if $L->join($R) != $T->named($join);
    push @wrong, "$l meet $r: " . $L->meet($R)->name if $L->meet($R) != $T->named($meet);
}
is( "@wrong[0 .. ($#wrong > 9 ? 9 : $#wrong)]", '', 'every pair: the subtype, the join and the meet' );
is( join( ' ', grep { $T->named($_)->name ne $_ } @names ), '', 'each answers its name' );

ok( $T->named('Int') == $T->named('Int'), 'one object a type' );
ok( $T->named('Int')->maybe == $T->named('Maybe[Int]'), 'and one a union' );
is( $T->named('Int')->parent->name, 'Num', "a type's parent" );
is( join( ' ', map { $_->name } $T->named('Maybe[Int]')->members->@* ), 'Int Undef', 'a Maybe is a union of two' );

for my $no ( 'Slot', 'Maybe[Slot]', 'Maybe[Scalar]', 'Maybe[None]', 'Maybe[Maybe[Int]]', '' ) {
    ok( !eval { $T->named($no); 1 } && $@ =~ /\AUnknown type: \Q$no\E/, "no type is named '$no'" );
}

for my $name (@names) {
    my $t = $T->named($name);
    push @wrong, $name if ref($t)->THAW( 'Sereal', $t->FREEZE('Sereal') ) != $t;
}
is( "@wrong", '', 'each thaws from what it freezes to, to itself' );
is( join( ' ', map { $_ ? 1 : 0 } $T->named('Int')->is('Int'), $T->named('Int')->is(qw(Str Int)), $T->named('Int')->is('Num'), $T->named('Maybe[Int]')->is('Int') ), '1 1 0 0', 'is: by name, and nothing below or above' );

# A CLASS'S OBJECT: the class and what it inherits from; or one of several classes'.
my $base = $T->object('Base');
my $foo  = $T->object( 'Foo', 'Base' );
my $bar  = $T->object( 'Bar', 'Base' );
my ( $str, $undef, $int, $object ) = map { $T->named($_) } qw(Str Undef Int Object);
is( $foo->name,  'Object[Foo]', "a class's object" );
is( $foo->class, 'Foo',         '... says its class' );
ok( $foo == $T->object( 'Foo', 'Base' ), '... is one object' );
ok( $foo != $T->object('Foo'), "... and not another program's Foo, which inherits from nothing" );
ok( $foo->is_subtype($base) && $foo->is_subtype($object) && $foo->is_subtype( $T->named('Ref') ), '... below its parent, and Object' );
ok( !$base->is_subtype($foo) && !$foo->is_subtype($bar), '... and not the other way, nor across' );
is( $foo->join($bar)->name, 'Object[Bar]|Object[Foo]', 'one of two classes' );
ok( $foo->join($bar) == $bar->join($foo), '... in either order' );
ok( $foo->is_subtype( $foo->join($bar) ) && $foo->join($bar)->is_subtype($base), '... above each, below their parent' );
ok( $foo->join($base) == $base,     'a class and its parent: the parent' );
ok( $foo->join($object) == $object, 'a class and any object: any object' );
is( $foo->join($undef)->name, 'Maybe[Object[Foo]]', 'or undef' );
is( $foo->join($undef)->join($bar)->name, 'Maybe[Object[Bar]|Object[Foo]]', 'two classes, or undef' );
is( $foo->join($str)->name, 'Object[Foo]|Str', 'an object or a string' );
ok( $foo->join($int)->join($str) == $foo->join($str), '... whose plain members join as ever' );
ok( $int->join($foo)->join( $T->named('ArrayRef') ) == $T->named('Scalar'), '... to one, which may take all' );
ok( $foo->plain == $object && $foo->join($bar)->plain == $object, 'the plain type of either is Object' );
ok( $foo->join($str)->plain == $T->named('Scalar') && $int->plain == $int, '... of a mixed one what they join to, of a plain one itself' );
ok( $foo->is('Object') && $foo->join($undef)->is('Maybe[Object]') && !$foo->is('BlessedRef'), 'is asks the plain type' );
ok( $foo->meet($bar) == $T->named('None') && $foo->meet($base) == $foo, 'meet' );
ok( $foo->join($bar)->meet($foo) == $foo && $foo->join($undef)->meet($object) == $foo, '... of a union, member by member' );
{
    my $many = $T->object('C0');
    $many = $many->join( $T->object("C$_") ) for 1 .. 7;
    is( scalar $many->members->@*, 8, 'eight classes are kept apart' );
    ok( $many->join( $T->object('C8') ) == $object, '... nine are an Object' );
}
for my $t ( $foo, $foo->join($bar), $foo->join($bar)->join($undef), $foo->join($str) ) {
    ok( ref($t)->THAW( 'Sereal', $t->FREEZE('Sereal') ) == $t, $t->name . ' thaws to itself' );
}

done_testing;
