# ABOUTME: Chalk::IR::Analysis::Flow::Type: a set of perl's types, how sets join, what a test leaves of
# ABOUTME: one, the number it is read as, and the Chalk::MOP::Type it is written as.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::IR::Analysis::Flow::Type;

my sub t ($text) { return Chalk::IR::Analysis::Flow::Type->named( split /\|/, $text ) }

# A set, written by its largest members.
for ( [ 'Int|ArrayRef' => 'ArrayRef|Int' ], [ 'Int|Str' => 'Str' ], [ 'True|False' => 'Boolean' ], [ 'Boolean|Int' => 'False|Int' ],
    [ 'Num|Inf|NaN' => 'Inf|NaN|Num' ], [ 'Undef|Str|DualVar|Glob|Ref' => 'Scalar' ], [ 'True|Int' => 'Int' ], [ 'None' => 'None' ],
    [ 'Blessed[Ref]|HashRef|ArrayRef' => 'ArrayRef|Blessed[Ref]|HashRef' ], [ 'Blessed[Ref[Hash]]|HashRef' => 'Blessed[Ref[Hash]]|HashRef' ],
    [ 'Blessed[Ref[Hash]]|Blessed[Ref]' => 'Blessed[Ref]' ], [ 'Scalar|Int' => 'Scalar' ], [ 'List|Int' => 'List' ] )
{
    is( t( $_->[0] )->text, $_->[1], "$_->[0] is $_->[1]" );
}
ok( t('Int|Undef') == t('Undef|Int'), 'one object to a set' );
ok( !eval { t('Frob'); 1 }, 'no type of that name' );

# Every pair of these joins to what holds both, whatever the order; and what a
# test or an operator makes of the wider one holds what it makes of the narrower.
my @all = map { t($_) } qw(None Undef False True Int Num Inf NaN Str DualVar Glob ArrayRef HashRef CodeRef ScalarRef Blessed[Ref[Hash]] Blessed[Ref] Regex Ref
    Boolean Scalar Int|Undef Str|Undef Int|ArrayRef Num|Inf|NaN Int|Inf True|Undef);
my @bad;
for my $x (@all) {
    for my $y (@all) {
        my $both = $x->join($y);
        push @bad, 'join ' . $x->text . ' ' . $y->text if $both != $y->join($x) || !$both->holds($x) || !$both->holds($y);
        for my $rule (qw(if_true if_false if_defined if_undef as_number as_string)) {
            push @bad, "$rule " . $x->text . ' ' . $y->text unless $both->$rule->holds( $x->$rule );
        }
    }
}
is( join( ', ', @bad ), '', 'joins are the same either way, and more in never gives less out' );

for ( [ if_true  => 'Int|Undef'   => 'Int' ],    [ if_true => 'Boolean' => 'True' ],     [ if_true => 'Undef'     => 'None' ],
    [ if_false   => 'Int|ArrayRef'=> 'Int' ],    [ if_false => 'Boolean' => 'False' ],   [ if_false => 'ArrayRef' => 'None' ],
    [ if_false   => 'Blessed[Ref]|Undef' => 'Blessed[Ref]|Undef' ], [ if_false => 'True' => 'None' ],
    [ if_defined => 'Str|Undef'   => 'Str' ],    [ if_undef => 'Scalar' => 'Undef' ],    [ if_undef => 'Int' => 'None' ],
    [ as_number  => 'Undef'       => 'Int' ],    [ as_number => 'Str' => 'Inf|NaN|Num' ], [ as_number => 'True' => 'True' ],
    [ as_number  => 'False|Num'   => 'Num' ],    [ as_number => 'HashRef' => 'Int' ],    [ as_number => 'None' => 'None' ],
    [ as_string  => 'Int'         => 'Int' ],    [ as_string => 'Undef|Int' => 'Str' ] )
{
    my ( $rule, $of, $is ) = $_->@*;
    is( t($of)->$rule->text, $is, "$rule of $of is $is" );
}

# The finished type, as every node carries it.
for ( [ 'True|False' => 'Boolean' ], [ True => 'Boolean' ], [ 'Int|Inf' => 'Num' ], [ NaN => 'Num' ], [ 'Int|Undef' => 'Maybe[Int]' ],
    [ 'Int|ArrayRef' => 'Scalar' ], [ 'False|Int' => 'Scalar' ], [ None => 'None' ], [ Scalar => 'Scalar' ], [ List => 'List' ],
    [ HashRef => 'HashRef' ], [ 'Blessed[Ref]' => 'BlessedRef' ], [ 'Blessed[Ref[Hash]]|Blessed[Ref[Array]]' => 'BlessedRef' ], [ 'HashRef|ArrayRef' => 'Ref' ], [ Undef => 'Undef' ], [ Glob => 'Scalar' ], [ 'Str|Undef' => 'Maybe[Str]' ] )
{
    is( t( $_->[0] )->to_stamp->name, $_->[1], "$_->[0] is written as $_->[1]" );
}

# The type of a constant.
my sub literal ( $kind, $value ) { return Chalk::IR::Analysis::Flow::Type->literal( $kind, $value )->text }
for ( [ integer => 3, 'Int' ], [ number => '1.5', 'Num' ], [ number => '1e+20', 'Int' ], [ number => '1e+308', 'Int' ],
    [ string => '3', 'Int' ], [ string => '-3', 'Int' ], [ string => '1.5', 'Num' ], [ string => '1e+20', 'Int' ],
    ( map { [ string => $_, 'Str' ] } '007', ' 3', '+3', '1e3', '-0', '3.0', 'Inf', 'NaN', '', 'hello', "3\n", '18446744073709551616', '1..', '1+2', '-', '1e+', '01' ),
    [ regex => 'a.c', 'Regex' ], [ code => 'main::f', 'CodeRef' ],
    [ boolean => '1', 'True' ], [ boolean => '', 'False' ], [ undef => undef, 'Undef' ], [ glob => 'STDIN', 'Glob' ], [ ref => 'x', 'Ref' ] )
{
    is( literal( $_->@[ 0, 1 ] ), $_->[2], "$_->[0] constant '" . ( $_->[1] // 'undef' ) . "' is $_->[2]" );
}
ok( !eval { Chalk::IR::Analysis::Flow::Type->literal( 'frob', 1 ); 1 }, 'a constant of a kind it does not know is no text' );

# WHERE A REFERENCE LEADS is part of a type: numbers of places, or anywhere.
{
    my $T = 'Chalk::IR::Analysis::Flow::Type';
    my ( $array, $hash ) = ( $T->ref_to( 'ArrayRef', 7 ), $T->ref_to( 'HashRef', 3 ) );
    my $both = $array->join($hash);
    is( join( ',', $both->places ), '3,7', 'both places' );
    for my $more ( [ 1 => '1,3,7' ], [ 3 => '3,7' ], [ 5 => '3,5,7' ], [ 7 => '3,7' ], [ 9 => '3,7,9' ] ) {
        my $one = $T->ref_to( 'ArrayRef', $more->[0] );
        is( join( ',', $both->join($one)->places ), $more->[1], "$more->[0] joins them in its order" );
        ok( $both->join($one) == $one->join($both), '... from either side' );
    }
    is( join( ',', $both->join( $T->ref_to( 'ArrayRef', 5 )->join( $T->ref_to( 'ArrayRef', 3 ) ) )->places ), '3,5,7', 'two and two' );
    is( $both->text, 'ArrayRef|HashRef', 'its kinds do not say where' );
    ok( $both == $hash->join($array), 'in either order it is one type' );
    ok( $array != $T->ref_to( 'ArrayRef', 8 ), 'another place is another type' );
    ok( $array->kinds == $T->ref_to( 'ArrayRef', 8 )->kinds, '... of the same kind' );
    ok( !$both->leads_anywhere, 'it leads to those alone' );
    ok( $both->join( $T->named('CodeRef') )->leads_anywhere, 'a reference that nothing is known of leads anywhere' );
    is( join( ',', $both->join( $T->named('Undef') )->if_no_ref->places ), '', 'what is no reference leads nowhere' );
    is( join( ',', $T->container(5)->places ), '5', 'an array or a hash itself is the place' );
}

done_testing;
