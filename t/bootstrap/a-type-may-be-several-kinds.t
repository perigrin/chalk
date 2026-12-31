# ABOUTME: A type may be a union of plain kinds, as Int|ArrayRef, and True or False alone: made by `either`, written
# ABOUTME: on the wire and read back as the same object, and a reader that knows no union still gets the plain type.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::MOP::Type;
use Chalk::IR::Analysis::Flow::Type;

my sub t      ($name)  { return Chalk::MOP::Type->named($name) }
my sub either (@names) { return Chalk::MOP::Type->either( map { t($_) } @names ) }
my sub again  ($type)  { return Chalk::MOP::Type->THAW( undef, $type->FREEZE(undef) ) }

my $both = either(qw(Int ArrayRef));
is( $both->text, 'ArrayRef|Int', 'an Int or a reference to an array' );
is( $both->plain->name, 'Scalar', '... whose plain type is what it was before' );
ok( $both->is('Scalar') && !$both->is('Int'), '... and is what a pass that knows no union asks for' );
ok( $both == either(qw(ArrayRef Int)),        'one object, in whatever order' );
ok( $both == either(qw(ArrayRef Int Int)),    '... and however often' );
ok( either(qw(Int Num)) == t('Num'),          'one below another is not kept' );
ok( either('Int') == t('Int'),                'of one, that one' );
ok( either() == t('None'),                    'of none, None' );
ok( either(qw(Int Undef)) == t('Maybe[Int]'), 'with undef, the type there was' );
is( either(qw(Int ArrayRef Undef))->text, 'ArrayRef|Int|Undef', '... beside two' );

# --- True and False
ok( either(qw(True False)) == t('Boolean'), 'both are a Boolean' );
is( either(qw(False ArrayRef))->text, 'ArrayRef|False', 'one of them, beside another kind' );
ok( t('True')->is('Boolean'),               'a pass that knows no True gets a Boolean' );
ok( t('True')->is_subtype( t('Boolean') ),  'True is below Boolean' );
ok( t('True')->meet( t('False') ) == t('None'), 'no value is both' );

ok( t('True')->is_subtype( t('Int') ) && !t('False')->is_subtype( t('Int') ), 'true is the Int 1, false is no Int' );
ok( either(qw(Boolean Int)) == either(qw(False Int)), 'so these two hold the same values, and are one type' );
is( either(qw(Boolean Int))->text, 'False|Int', '... written in one way' );
ok( either(qw(Boolean Int))->meet( either(qw(Boolean ArrayRef)) ) == t('Boolean'), '... and have both booleans in common with another' );

# --- infinity and not-a-number: CORE.tpm's Num has neither
ok( !t($_)->is_subtype( t('Num') ) && t($_)->is_subtype( t('Str') ), "$_ is no Num; its text is a Str" ) for qw(Inf NaN);
ok( either(qw(Num Inf))->is('Num'), 'a pass that knows no Inf gets a Num' );

# --- what a blessed reference is of
ok( either( 'Blessed[Ref[Hash]]', 'HashRef' )->is('Ref'), 'a hash, blessed or not' );
ok( either( 'Blessed[Ref[Hash]]', 'BlessedRef' ) == t('BlessedRef'), 'any blessed reference takes in that of a hash' );

# --- the order
ok( t('Int')->is_subtype($both),       'each member is below it' );
ok( !t('Num')->is_subtype($both),      'a wider one is not' );
ok( $both->is_subtype( t('Scalar') ),  'and it is below what holds all of them' );
ok( !$both->is_subtype( t('Str') ),    '... not below what holds one' );
ok( $both->join( t('Str') ) == either(qw(Str ArrayRef)), 'joined, it keeps its kinds' );
ok( t('HashRef')->join($both) == either(qw(Int ArrayRef HashRef)), '... from either side' );
ok( $both->meet( either(qw(Num HashRef)) ) == t('Int'), 'what two have in common' );
ok( $both->meet( either(qw(Num ArrayRef Undef)) ) == $both, '... may be several kinds' );
ok( $both->maybe == either(qw(Int ArrayRef Undef)),  'or undef' );
ok( t('Int')->join( t('ArrayRef') ) == t('Scalar'),  'two plain types join as they did' );

# --- with objects of a class
my $foo = Chalk::MOP::Type->object('Foo');
my $all = Chalk::MOP::Type->either( $foo, $both );
is( $all->text, 'ArrayRef|Int|Object Foo', 'an object beside them' );
ok( Chalk::MOP::Type->either( $foo, t('Str') ) == $foo->join( t('Str') ), 'the union there was, of an object and one kind' );
ok( Chalk::MOP::Type->either( t('Int'), map { Chalk::MOP::Type->object("K$_") } 1 .. 9 ) == either(qw(Int Object)), 'objects of more than 8 classes are of any' );

# --- the wire
ok( again($_) == $_, 'read back: ' . $_->text ) for $both, $all, t('True'), either(qw(Int ArrayRef Undef)), t('Maybe[Int]'), t('Int'), $foo->maybe;

# --- the same kinds as the analysis has: a set of its, said as a type, is to a pass that knows no union what it is given now
my @kinds = ( qw(Undef False True Int Num Inf NaN Str DualVar ArrayRef HashRef CodeRef ScalarRef GlobRef Regex Ref Boolean Scalar),
    map {"Blessed[Ref[$_]]"} qw(Array Hash Code Scalar Glob) );
my @differ;
for my $x (@kinds) {
    for my $y (@kinds) {
        my ( $flow_x, $flow_y ) = map { Chalk::IR::Analysis::Flow::Type->named($_) } $x, $y;
        my $flow = $flow_x->join($flow_y);
        push @differ, "$x|$y is written " . either( $x, $y )->text . ', not ' . $flow->text if either( $x, $y )->text =~ s/\AMaybe\[(.+)\]\z/$1|Undef/r ne join '|', sort { ( $a eq 'Undef' ) <=> ( $b eq 'Undef' ) || $a cmp $b } split /\|/, $flow->text;
        push @differ, "$x|$y is given as " . either( $x, $y )->plain->name                  if either( $x, $y )->plain != $flow->to_stamp;
        push @differ, "$x is below $y in one of them"                                       if !!$flow_y->holds($flow_x) ne !!t($x)->is_subtype( t($y) );
    }
}
is( join( "\n", @differ[ 0 .. ( $#differ > 9 ? 9 : $#differ ) ] ), '', 'every two kinds, as Chalk::IR::Analysis::Flow has them' );

# --- join, meet and the order hold together, whatever the types
my @some = ( ( map { t($_) } @kinds, 'None', 'List', 'Object', 'Unknown' ), $both, $all, $foo, $foo->maybe, either(qw(Boolean Int)), either(qw(Int Undef HashRef)), either(qw(True Undef)) );
my @bad;
for my $x (@some) {
    for my $y (@some) {
        my $pair = $x->text . ' and ' . $y->text;
        my $any  = Chalk::MOP::Type->either( $x, $y );
        push @bad, "either of $pair"      if !$x->is_subtype($any) || !$y->is_subtype($any) || $any != Chalk::MOP::Type->either( $y, $x );
        push @bad, "join of $pair"        if !$x->is_subtype( $x->join($y) ) || !$y->is_subtype( $x->join($y) );
        push @bad, "meet of $pair"        if !$x->meet($y)->is_subtype($x) || !$x->meet($y)->is_subtype($y);
        push @bad, "$pair are not one"    if $x != $y && $x->is_subtype($y) && $y->is_subtype($x);
        push @bad, "$pair, read back"     if again($any) != $any;
    }
}
is( join( "\n", @bad[ 0 .. ( $#bad > 9 ? 9 : $#bad ) ] ), '', 'every two of them' );

done_testing;
