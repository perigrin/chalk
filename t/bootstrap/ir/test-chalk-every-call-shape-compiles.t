# ABOUTME: Every way chalk's t/ calls Test::Chalk (t/data/test-chalk-call-shapes.tsv: function,
# ABOUTME: argument position, argument kind) compiles through B::SoN, T2 and lli and prints perl's bytes.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

# WHY: Test::Chalk's own test (test-chalk-gives-test-more-s-tap.t) proves each
# function on calls with constants. Chalk's tests call it with variables,
# elements, call results, closures' variables: whether a call compiles
# depends on its arguments. Each row of the census is one program: the call
# with every argument a constant but the one of the row's kind. The oracle is
# perl running the same program (Test::Chalk under perl is Test::More's bytes:
# test-chalk-under-perl.t).

# The constant arguments each function is called with.
my %BASE = (
    ok => [ q{1}, q{'n'} ],   is => [ q{'a'}, q{'a'}, q{'n'} ], isnt => [ q{'a'}, q{'b'}, q{'n'} ],
    like => [ q{'ab'}, 'qr/a/', q{'n'} ], unlike => [ q{'ab'}, 'qr/z/', q{'n'} ],
    cmp_ok => [ '1', q{'=='}, '1', q{'n'} ], is_deeply => [ q{[1]}, q{[1]}, q{'n'} ],
    isa_ok => [ '[]', q{'ARRAY'}, q{'n'} ], ref_ok => [ '[]', q{'ARRAY'}, q{'n'} ], can_ok => [ q{'Foo'}, q{'new'} ],
    diag => [ q{'d'}, q{'e'}, q{'f'}, q{'g'} ], note => [ q{'n'} ], pass => [ q{'n'} ], fail => [ q{'n'} ],
    plan => [ q{'tests'}, '1' ], skip => [ q{'why'}, '1' ], subtest => [ q{'s'}, 'sub { ok(1) }' ],
    BAIL_OUT => [ q{'stop'} ], explain => [ '[1]' ], dies => [ 'sub { die "x\n" }' ], lives => [ 'sub { 1 }' ],
    done_testing => [],
);

# kind($e, $n) -> (prelude, expression): the argument $e as the kind of value
# the census saw there.
my %KIND = (
    const             => sub ( $e, $n ) { ( '', $e ) },
    'my-scalar'       => sub ( $e, $n ) { ( "my \$v$n = $e;", "\$v$n" ) },
    'captured-scalar' => sub ( $e, $n ) { ( "my \$v$n = $e;", "\$v$n", 'closure' ) },
    'my-array'        => sub ( $e, $n ) { ( "my \@a$n = ($e);", "\@a$n" ) },
    'op:rv2av'        => sub ( $e, $n ) { ( "my \$ar$n = [$e];", "\@\$ar$n" ) },
    'our-scalar'      => sub ( $e, $n ) { ( "our \$g$n = $e;", "\$g$n" ) },
    element           => sub ( $e, $n ) { ( "my \%h$n = (k => $e);", "\$h$n\{k}" ) },
    call              => sub ( $e, $n ) { ( "sub f$n { return $e }", "f$n()" ) },
    'string-expr'     => sub ( $e, $n ) { ( "my \$s$n = 'z';", "\"\$s$n\" . $e" ) },
    compare           => sub ( $e, $n ) { ( '', "($e eq $e)" ) },
    match             => sub ( $e, $n ) { $e =~ /^qr/ ? ( '', $e ) : ( '', "('ab' =~ /a/)" ) },
    'anon-sub'        => sub ( $e, $n ) { $e =~ /^sub/ ? ( '', $e ) : ( '', "sub { $e }" ) },
    'anon-ref'        => sub ( $e, $n ) { $e =~ /^\[/ ? ( '', $e ) : ( '', "[$e]" ) },
    'ref-of'          => sub ( $e, $n ) { ( "my \$r$n = $e;", "\\\$r$n" ) },
    'list-expr'       => sub ( $e, $n ) { ( "my \%k$n = (k => $e);", "keys \%k$n" ) },
    'op:dor'          => sub ( $e, $n ) { ( "my \$u$n;", "(\$u$n // $e)" ) },
    'op:and'          => sub ( $e, $n ) { ( '', "(1 && $e)" ) },
    'op:or'           => sub ( $e, $n ) { ( '', "(0 || $e)" ) },
    'op:cond_expr'    => sub ( $e, $n ) { ( "my \$c$n = 1;", "(\$c$n ? $e : 0)" ) },
    'op:scalar'       => sub ( $e, $n ) { ( "my \@s$n = ($e);", "scalar(\@s$n)" ) },
    'op:padrange'     => sub ( $e, $n ) { ( "my (\$p$n, \$q$n) = ($e, $e);", "\"\$p$n \$q$n\"" ) },
    'op:undef'        => sub ( $e, $n ) { ( '', 'undef' ) },
    'op:emptyavhv'    => sub ( $e, $n ) { ( '', '[]' ) },
    'op:leavetry'     => sub ( $e, $n ) { ( '', "eval { $e }" ) },
    'op:leave'        => sub ( $e, $n ) { ( '', "do { $e }" ) },
    'op:lslice'       => sub ( $e, $n ) { ( '', "($e, 2)[0]" ) },
    'op:length'       => sub ( $e, $n ) { ( '', "length($e)" ) },
    'op:ref'          => sub ( $e, $n ) { ( '', 'ref([])' ) },
    'op:nbit_and'     => sub ( $e, $n ) { ( "my \$b$n = 3;", "(\$b$n & 1)" ) },
    'op:add'          => sub ( $e, $n ) { ( "my \$i$n = 1;", "(\$i$n + 1)" ) },
    'op:subtract'     => sub ( $e, $n ) { ( "my \$i$n = 3;", "(\$i$n - 1)" ) },
    'op:multiply'     => sub ( $e, $n ) { ( "my \$i$n = 3;", "(\$i$n * 2)" ) },
    'op:divide'       => sub ( $e, $n ) { ( "my \$i$n = 4;", "(\$i$n / 2)" ) },
    'op:right_shift'  => sub ( $e, $n ) { ( "my \$i$n = 4;", "(\$i$n >> 1)" ) },
    'op:grepwhile'    => sub ( $e, $n ) { ( "my \@w$n = (0, 1, 2);", "(grep { \$_ } \@w$n)" ) },
    'op:backtick'     => sub ( $e, $n ) { ( '', 'scalar qx(echo a)' ) },
    'op:ftfile'       => sub ( $e, $n ) { ( '', q{-f 'Makefile.PL'} ) },
    'op:ftdir'        => sub ( $e, $n ) { ( '', q{-d 't'} ) },
    'op:ftis'         => sub ( $e, $n ) { ( '', q{-e 't'} ) },
    'op:fteexec'      => sub ( $e, $n ) { ( '', q{-x 't'} ) },
    'op:refaddr'      => sub ( $e, $n ) { ( "use Scalar::Util (); my \$ra$n = [];", "Scalar::Util::refaddr(\$ra$n) == Scalar::Util::refaddr(\$ra$n)" ) },
    'op:reftype'      => sub ( $e, $n ) { ( 'use Scalar::Util ();', 'Scalar::Util::reftype([])' ) },
    'op:blessed'      => sub ( $e, $n ) { ( 'use Scalar::Util ();', 'Scalar::Util::blessed([])' ) },
    '-'               => sub ( $e, $n ) { ( '', '' ) },
);

# row($func, $pos, $kind, $n) -> the row's statements; $n keeps its names apart
sub row ( $func, $pos, $kind, $n ) {
    my @args = $BASE{$func}->@*;
    my ( $pre, $expr, $how ) = $kind eq '-' ? ('') : $KIND{$kind}->( $args[ $pos - 1 ], $n );
    $args[ $pos - 1 ] = $expr if defined $expr;
    my $call = "$func(" . join( ', ', @args ) . ")";
    $call = "diag($call)"                   if $func eq 'explain';
    $call = "SKIP: { $call; ok(0); }"       if $func eq 'skip';
    $call = "ok(defined($call))"            if $func eq 'dies' || $func eq 'lives';
    $call = "sub { $call }->()"             if ( $how // '' ) eq 'closure';
    # (a plan is a subtest's: one program has one plan of its own)
    return "subtest 'plan $n' => sub { $pre $call; ok(1) };\n" if $func eq 'plan';
    return "$pre\n$call;\n";
}

# THE PROGRAM: every row once, then done_testing (its own row), then the
# BAIL_OUTs (each ends the run: perl's bytes say where).
my ( @body, @bail, $n );
open my $in, '<', 't/data/test-chalk-call-shapes.tsv' or die $!;
while (<$in>) {
    next if /^#/;
    chomp;
    my ( $func, $pos, $kind ) = split /\t/;
    $n++;
    die "no program for $func/$pos $kind: add it to %BASE or %KIND\n" unless $BASE{$func} && $KIND{$kind};
    next if $func eq 'done_testing';
    push @{ $func eq 'BAIL_OUT' ? \@bail : \@body }, row( $func, $pos, $kind, $n );
}
cmp_ok( $n, '>', 200, 'every row of the census is in the program' );
my ( $fh, $path ) = Chalk::Test::Temp->file('.t');
print $fh "use 5.42.0;\nuse lib 't/lib';\nuse Test::Chalk;\npackage Foo { sub new { bless {}, shift } }\n", @body, "done_testing;\n", @bail;
close $fh;
my $r = Chalk::CodeGen::Harness::TapDiff->compare($path);
# (A FAILING ROW'S DIAG NAMES A REFERENCE BY ITS ADDRESS, `ARRAY(0x...)`:
# never the same in two runs, perl's or chalk's. Masked, nothing else.)
my $mask = sub ($s) { ( $s // '' ) =~ s/\(0x[0-9a-f]+\)/(0x)/gr };
my @diff = $r->{verdict} =~ /\A(?:SAME|DIFFERS)\z/ ? grep { $mask->( $r->{perl}{$_} ) ne $mask->( $r->{llvm}{$_} ) } qw(out err exit) : ('verdict');
is( "@diff", '', 'every way chalk\'s tests call Test::Chalk compiles and prints perl\'s bytes' )
    or diag( $r->{verdict}, ' ', $r->{why} // '', "\n(the program: $path)" );
done_testing;
