# ABOUTME: Runs each program of t/corpus/flow under perl with its arguments: every value perl has at a
# ABOUTME: marked line must be in the type the mark gives, so no analysis is held to a wrong mark.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::FlowCase qw(flow_cases values_under_perl);
use Chalk::Test::FlowValues ();

# What is in a type, and what is not.
my @in = (
    [ 'Int',       7, '7', -3, 1e15, !!1 ],
    [ 'Num',       7, 2.5, '2.5' ],
    [ 'Str',       'a', '', '3.0', 7, 2.5 ],
    [ 'Undef',     undef ],
    [ 'True',      !!1, 1 ],
    [ 'False',     !!0 ],
    [ 'Inf',       9**9**9, -9**9**9 ],
    [ 'NaN',       9**9**9 - 9**9**9 ],
    [ 'ArrayRef',  [], bless [], 'K' ],
    [ 'HashRef',   {} ],
    [ 'CodeRef',   sub ($) { 1 } ],
    [ 'ScalarRef', \1 ],
    [ 'Glob',      *STDOUT ],
    [ 'GlobRef',   \*STDOUT ],
    [ 'Ref',       [], {} ],
    [ 'Blessed[Ref]',        bless( [], 'K' ), bless( {}, 'K' ) ],
    [ 'Blessed[Ref[Array]]', bless [], 'K' ],
    [ 'Int | Undef',         1, undef ],
    [ 'Scalar',              1, undef, [] ],
);
my @out = (
    [ 'Int',       2.5, 'a', '', '7 ', '3.0', undef, !!0, [], 9**9**9 ],
    [ 'Num',       'a', '3.0', undef, !!0, 9**9**9, 9**9**9 - 9**9**9 ],
    [ 'Str',       undef, [], !!0, *STDOUT ],
    [ 'Undef',     0, '', !!0 ],
    [ 'True',      !!0, 2, 'a' ],
    [ 'False',     0, '', undef, !!1 ],
    [ 'ArrayRef',  {}, 'ARRAY(0x1)', undef ],
    [ 'Glob',      \*STDOUT, '*main::STDOUT' ],
    [ 'Blessed[Ref]',        [] ],
    [ 'Blessed[Ref[Array]]', [], bless( {}, 'K' ) ],
    [ 'Int | Undef',         'a' ],
    [ 'None',                1, undef ],
);
for my $row (@in)  { my ( $t, @v ) = @$row; ok( !( grep { !Chalk::Test::FlowValues::holds( $t, $_ ) } @v ), "in $t" ) }
for my $row (@out) { my ( $t, @v ) = @$row; ok( !( grep { Chalk::Test::FlowValues::holds( $t, $_ ) } @v ), "not in $t" ) }
ok(  Chalk::Test::FlowValues::holds( 'List[Int, Undef]', 1, undef ), 'a list has a type to each position' );
ok( !Chalk::Test::FlowValues::holds( 'List[Int, Undef]', 1 ),        '... and as many values' );
ok(  Chalk::Test::FlowValues::holds( 'List[Int?, Str...]', 1, 'a', 'b' ) && Chalk::Test::FlowValues::holds('List[Int?, Str...]'), 'a position may be missing, and the rest be many' );
ok( !Chalk::Test::FlowValues::holds( 'List[Int, Str...]', 1, [] ),   '... each of its type' );
ok(  Chalk::Test::FlowValues::holds( 'List[Scalar]', undef ),        'a list of one' );

my @cases = flow_cases();
is( scalar @cases, 472, 'every program is here' );
is( scalar( map { $_->{marks}->@* } @cases ), 704, 'and every mark' );
for my $case (@cases) {
    my @bad;
    my @times = (0) x $case->{marks}->@*;
    for my $run ( $case->{runs}->@* ) {
        for my $seen ( values_under_perl( $case, $run ) ) {
            my ( $n, $fits, $what ) = @$seen;
            $times[$n]++;
            my $m = $case->{marks}[$n];
            push @bad, "run '$run', line $m->{line}: $m->{expr} is $what, not in $m->{type}" unless $fits;
        }
    }
    for my $n ( 0 .. $#times ) {
        my $m = $case->{marks}[$n];
        push @bad, "line $m->{line}: no run gets there" if !$times[$n] && $m->{type} ne 'None';
    }
    ok( !@bad, $case->{name} ) or diag join "\n", @bad;
}

done_testing;
