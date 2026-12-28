# ABOUTME: A string T2 makes is freed after its last use: 100 more passes of a loop leave no more strings,
# ABOUTME: whichever way each pass goes -- and the program, checked, still says what perl's does.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
$ENV{CHALK_T2_CHECK_HEAP} = 1;    # (read as the runtime is made: before TapDiff loads it)
require Chalk::CodeGen::Harness::TapDiff;

# ran($cmd, $n) -> (STDOUT and exit, how many strings, boxed or not, were left)
sub ran ( $cmd, $n ) {
    local $ENV{T2_N} = $n;
    local $ENV{CHALK_T2_HEAP_REPORT} = 1;
    my ( undef, $err ) = Chalk::Test::Temp->file('.err');
    my $out = qx($cmd 2>$err);
    $out .= 'exit ' . ( $? >> 8 );
    open my $fh, '<', $err or die $!;
    my $said = join '', readline $fh;
    my $left = $said =~ /^heap: /m ? 0 : undef;    # (undef: nothing was counted)
    $left += $1 while $said =~ /^heap: (?:boxed )?string blocks (\d+) /mg;
    return ( $out . ( $said =~ /^(T2: .*)/m ? $1 : '' ), $left );
}

my @PROGRAMS = (
    # one block
    [ 'a concatenation measured' => 'my $t = 0; for my $i (1 .. $n) { $t += length( "ab" . $i . "c" ) } say $t;' ],
    [ 'one compared'             => 'my $t = 0; for my $i (1 .. $n) { $t++ if "x$i" eq "x3" } say $t;' ],
    [ 'one unused'               => 'for my $i (1 .. $n) { my $s = "x$i" } say $n;' ],
    [ 'one used twice'           => 'my $t = 0; for my $i (1 .. $n) { my $s = "x$i"; $t += length( $s . $s ) } say $t;' ],
    [ 'uc, substr, x'            => 'my $t = 0; for my $i (1 .. $n) { my $s = uc "a$i"; $t += length( substr( $s, 1 ) . $s x 2 ) } say $t;' ],
    [ 'join and sprintf'         => 'my $t = 0; for my $i (1 .. $n) { $t += length join( "-", 1, 2 ) . sprintf( "%03d|%s", $i, "z" ) } say $t;' ],
    # ways: a branch, a merge, out of a loop
    [ 'one used on one way only' => 'my $t = 0; for my $i (1 .. $n) { my $s = "x$i"; if ( $i % 2 ) { $t += length $s } } say $t;' ],
    [ 'a merge of a new one and a constant' => 'my $t = 0; for my $i (1 .. $n) { my $s = $i % 2 ? "x$i" : "none"; $t += length $s } say $t;' ],
    [ 'one or another'           => 'my $t = 0; for my $i (1 .. $n) { my $s = "x$i"; my $u = $i % 3 ? $s : "y$i"; $t += length( $u . $s ) } say $t;' ],
    [ 'one carried round the loop' => 'my $s = ""; for my $i (1 .. $n) { $s = $s . "x"; $s = "" if length $s > 5 } say $s if $n < 0; say "done";' ],
    [ 'last with one in hand'    => 'my $t = 0; for my $i (1 .. $n) { for my $j (1 .. 3) { my $s = "$i-$j"; last if $j == 2; $t += length $s } } say $t;' ],
    [ 'a while loop'             => 'my ( $i, $t ) = ( 0, 0 ); while ( $i < $n ) { my $s = "k$i"; $i++; next if $s eq "k4"; $t += length $s } say $t;' ],
    [ 'and, or'                  => 'my $t = 0; for my $i (1 .. $n) { my $s = ( $i % 2 && "x$i" ) || "even"; $t += length $s } say $t;' ],
    # subs
    [ 'a sub of a new one'       => 'sub f ($x) { return "<$x>" } my $t = 0; for my $i (1 .. $n) { $t += length f($i) } say $t;' ],
    [ 'a sub that gives back its parameter' => 'sub f ($x) { return $x } my $t = 0; for my $i (1 .. $n) { $t += length( f("x$i") . "y" ) } say $t;' ],
    [ 'a sub that gives back an element' => 'my @k = ( "a" . $n, "b" . $n ); sub f ($i) { return $k[$i] } my $t = 0; for my $i (1 .. $n) { $t .= f( $i % 2 ); $t = "" if length $t > 20 } say $k[0], $k[1];' ],
    [ 'one, or its parameter'    => 'sub f ($x) { return $x if $x eq "x3"; return $x . "!" } my $t = 0; for my $i (1 .. $n) { $t += length f("x$i") } say $t;' ],
    # what an op makes for itself: of numbers, of strings, of characters past 0xFF
    ( map {
        my ( $kind, $v ) = @$_;
        map { [ "$_->[0], of $kind" => "my \$t = 0; for my \$i (1 .. \$n) { my \$v = $v; $_->[1] } say \$t;" ] }
            [ 'concatenation' => '$t += length( $v . $v )' ], [ 'comparison' => '$t++ if $v lt "m"; $t++ if $v eq "5"' ],
            [ 'index' => '$t += index( $v, "5" )' ], [ 'substr' => '$t += length substr( $v, 0, 2 )' ], [ 'length' => '$t += length $v' ],

            [ 'x' => '$t += length( $v x 3 )' ], [ 'ord' => '$t += ord $v' ], [ 'a hash read' => 'my %h; $t++ unless $h{$v}; $t++ if exists $h{$v}' ];
    } [ 'numbers', '$i * 1.5' ], [ 'strings', '"s" . $i' ], [ 'wide characters', 'chr( 0x100 + $i ) . "5"' ] ),
    [ 'a number read from a string' => 'my $t = 0; for my $i (1 .. $n) { my $s = "1$i"; $t += $s; $t++ if $s > 50; $s++; $t -= -$s } say $t;' ],
    [ 'sprintf'    => 'my $t = 0; for my $i (1 .. $n) { $t += length sprintf( "%s-%d-%.2f-%5s", "a$i", $i, $i / 3, 1.5 ) } say $t;' ],
    [ 'bits of strings' => 'my $t = 0; for my $i (1 .. $n) { $t += length( "a$i" ^ "b$i" ) } say $t;' ],
    [ 'pack and unpack' => 'my $t = 0; for my $i (1 .. $n) { my $s = pack( "Q", $i ); $t += length "" . unpack( "q", $s ) } say $t;' ],
    [ 'quotemeta, lc, ucfirst' => 'my $t = 0; for my $i (1 .. $n) { my $s = "A.$i"; $t += length( quotemeta($s) . lc($s) . ucfirst( "x$i" ) ) } say $t;' ],
    [ 'chop and chomp' => 'my $t = 0; for my $i (1 .. $n) { my $s = "x$i\n"; chomp $s; my $u = "y$i"; chop $u; $t += length( $s . $u ) } say $t;' ],
    # dying
    [ 'a die with one in hand'   => 'sub f ($x) { die "odd\n" if $x eq "x3"; return "<$x>" } my $t = 0; for my $i (1 .. $n) { my $s = "s$i"; my $u = eval { f( "x" . $i % 3 ) } // "none"; $t += length( $u . $s ) } say $t;' ],
);

# STORED AND READ BACK: what a container keeps stays there, whatever is freed around it.
my @KEPT = (
    [ 'elements' => 'my @k; for my $i (1 .. $n) { my $s = "x$i"; push @k, $s; $k[0] = $s . $k[0] if $i < 5 } say "@k[0 .. 4]";' ],
    [ 'keys'     => 'my %h; for my $i (1 .. $n) { my $s = "k" . $i % 7; $h{$s} .= "v$s" if length( $h{$s} // "" ) < 9; } say join ",", map { "$_=$h{$_}" } sort keys %h;' ],
    [ 'a closure' => 'my @c; for my $i (1 .. $n) { my $s = "c$i"; push @c, sub { $s = $s . "."; return $s } } $_->() for @c; say $c[2]->(), $c[3]->();' ],
    [ 'fields'   => 'use feature "class"; class P { field $n :param; method n { return $n } method set ($v) { $n = $v; return $self } } my @p = map { P->new( n => "p$_" ) } 1 .. $n; $_->set( $_->n . "!" ) for @p; say $p[1]->n, $p[3]->n, ref $p[0];' ],
    [ 'the same string twice' => 'my @k; for my $i (1 .. $n) { my $s = "x$i"; push @k, $s, $s, "$s" } say "@k[0 .. 5]";' ],
    [ 'a reference as a string' => 'my @k = map { [ $_ ] } 1 .. $n; my %h; $h{ $_ } = $_->[0] for @k; say $h{ $k[3] };' ],
    [ 'overloaded' => 'package O; use overload q("") => "str", "+" => "add"; sub str { return $_[0]{n} } sub add { return "[" . $_[0]{n} . $_[1] . "]" } package main; my $o = bless { n => "o" . $n }, "O"; my $t = 0; for (1 .. $n) { $t += length( $o + "x" ) + length "$o" } say $t; say $o->{n};' ],
    [ 'dies'      => 'my @e; for my $i (1 .. $n) { eval { die "e$i\n" }; push @e, $@ } print @e[ 1, 3 ]; for my $i (1 .. $n) { eval { die "f$i" }; } print $@;' ],
);

for my $case ( ( map { [ @$_, 1 ] } @PROGRAMS ), @KEPT ) {
    my ( $name, $src, $freed ) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh 'use v5.42; no warnings; my $n = 0 + $ENV{T2_N}; ', $src, "\n";
    close $fh;
    my $ll = eval { Chalk::CodeGen::Harness::TapDiff->ll_of($pl) };
    ok( $ll, "$name: lowered" ) or do { diag $@; next };
    my ( $perl ) = ran( "$^X $pl", 120 );
    my ( $out, $many ) = ran( "$LLI $ll", 120 );
    is( $out, $perl, "$name: as perl" );
    next unless $freed;
    my ( undef, $few ) = ran( "$LLI $ll", 20 );
    ok( defined $many && defined $few, '...and what is left was counted' );
    is( ( $many // 1 ) - ( $few // 0 ), 0, '...and 100 more passes leave no more strings' );
}

done_testing;
