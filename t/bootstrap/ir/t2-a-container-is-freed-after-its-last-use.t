# ABOUTME: An array, hash, object, cell or closure is freed after its last use: 100 more passes of a loop leave no more
# ABOUTME: blocks of any kind -- and the program, checked, still says what perl's does.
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

# ran($cmd, $n) -> (STDOUT and exit, { kind => how many blocks of it were left })
sub ran ( $cmd, $n ) {
    local $ENV{T2_N} = $n;
    local $ENV{CHALK_T2_HEAP_REPORT} = 1;
    my ( undef, $err ) = Chalk::Test::Temp->file('.err');
    my $out = qx($cmd 2>$err);
    $out .= 'exit ' . ( $? >> 8 );
    open my $fh, '<', $err or die $!;
    my $said = join '', readline $fh;
    my %left = $said =~ /^heap: (.+?) blocks (\d+) /mg;
    return ( $out . ( $said =~ /^(T2: .*)/m ? $1 : '' ), \%left );
}

my $P = 'use feature "class"; class P { field $n :param; field @l; field %h; method n { return $n } method add ($v) { push @l, $v; $h{$v} = 1; $n = $v; return $self } method c { return scalar(@l) + keys %h } } ';
my @PROGRAMS = (
    # one pass's own
    [ 'an array'            => 'my $t = 0; for my $i (1 .. $n) { my @a = ( $i, "x$i" ); push @a, "y$i"; $t += @a; $t += length $a[2] } say $t;' ],
    [ 'a hash'              => 'my $t = 0; for my $i (1 .. $n) { my %h = ( a => "x$i", "k$i" => 2 ); $h{b} = "y$i"; $t += keys %h; $t += length $h{"a"} } say $t;' ],
    [ 'references'          => 'my $t = 0; for my $i (1 .. $n) { my $r = [ $i, [ "x$i" ], { k => [ "y$i" ] } ]; $t += length( $r->[1][0] . $r->[2]{k}[0] ) } say $t;' ],
    [ 'one kept elsewhere for a while' => 'my @k; my $t = 0; for my $i (1 .. $n) { my $r = [ "x$i" ]; push @k, $r; shift @k if @k > 3; $t += length $k[0][0] } say $t;' ],
    [ 'one overwritten'     => 'my $r = [ 0 ]; for my $i (1 .. $n) { $r = [ $r->[0] + 1, "x$i" ] } say $r->[0] == $n;' ],
    [ 'an element overwritten' => 'my @a = ( 0, 0 ); my %h; for my $i (1 .. $n) { $a[ $i % 2 ] = [ "x$i" ]; $h{ $i % 3 } = { v => "y$i" } } say ref $a[1], ref $h{1};' ],
    [ 'shift, pop, splice, delete' => 'my $t = 0; for my $i (1 .. $n) { my @a = map { "e$_" } 1 .. 8; my %h = ( a => "h$i", b => 1 ); my $s = shift @a; my $p = pop @a; my @x = splice @a, 1, 2; my $d = delete $h{a}; $t += length "$s$p@x$d@a" } say $t;' ],
    [ 'lists'               => 'my $t = 0; for my $i (1 .. $n) { my @a = sort { $b cmp $a } map { "e$_" } 1 .. 5; my @g = grep { $_ ne "e3" } @a; my @r = reverse @g; my @s = @r[ 0, 1 ]; $t += length join ",", @a, @g, @r, @s } say $t;' ],
    [ 'hash lists'          => 'my $t = 0; for my $i (1 .. $n) { my %h = map { ( "k$_" => "v$_" ) } 1 .. 4; my @k = sort keys %h; my @v = values %h; my %c = ( %h, x => 1 ); my @s = @h{ "k1", "k2" }; $t += length( "@k@s" ) + @v + keys %c } say $t;' ],
    [ 'copies'              => 'my @a = map { "x$_" } 1 .. 4; my %h = ( a => "b" . $n ); my $t = 0; for my $i (1 .. $n) { my @b = @a; my %c = %h; $b[0] = "z$i"; $t += @b + keys %c } say $t, $a[0];' ],
    [ 'split and join'      => 'my $t = 0; for my $i (1 .. $n) { my @p = split /,/, "a$i,b,c"; my ( $x, $y ) = split /-/, "p$i-q"; $t += length join "+", @p, $x, $y } say $t;' ],
    [ 'nothing used'        => 'for my $i (1 .. $n) { my @a = ( "x$i" ); my %h = ( "x$i" => [] ); my $r = { a => 1 } } say "ok";' ],
    # ways
    [ 'next and last'       => 'my $t = 0; for my $i (1 .. $n) { my $r = [ "x$i" ]; next if $i % 3 == 0; for my $j (1 .. 3) { my $q = [ $r, $j ]; last if $j == 2; $t += length $q->[0][0] } } say $t;' ],
    [ 'foreach'             => 'my $t = 0; for my $i (1 .. $n) { my @a = ( "x$i", "y" ); $_ .= "!" for @a; for my $e (@a) { $e .= "?"; $t += length $e } } say $t;' ],
    [ 'a string built up in a hash' => 'my %h; for my $i (1 .. $n) { $h{x} .= "x$i"; $h{x} = "" if length $h{x} > 20; $h{l}{ $i % 4 }++ } say scalar keys $h{l}->%*;' ],
    # subs and closures
    [ 'a sub of an array'   => 'sub f (@l) { my @r = map { "<$_>" } @l; return @r } my $t = 0; for my $i (1 .. $n) { my @x = f( $i, "a" ); $t += length "@x"; $t += scalar( my @y = f($i) ) } say $t;' ],
    [ 'a sub of a reference' => 'sub f ($x) { return { v => $x, l => [ $x, $x ] } } sub g ($r) { return $r->{l} } my $t = 0; for my $i (1 .. $n) { my $r = f("x$i"); my $l = g($r); $t += length "$l->[1]$r->{v}" } say $t;' ],
    [ 'arguments written'   => 'sub f { $_[0] .= "!"; my $x = shift; return length $x } my $t = 0; for my $i (1 .. $n) { my $s = "x$i"; $t += f($s); $t += length $s } say $t;' ],
    [ 'a closure'           => 'my $t = 0; for my $i (1 .. $n) { my $s = "x$i"; my $c = sub ($y) { $s .= $y; return $s }; $c->("a"); $t += length $c->("b"); $t += length $s } say $t;' ],
    [ 'a closure of a closure' => 'my $t = 0; for my $i (1 .. $n) { my $s = "x$i"; my $c = sub { my $z = "$s-"; return sub { return $s . $z } }; $t += length $c->()->() } say $t;' ],
    [ 'a closure of nothing' => 'sub m1 ($c) { return $c->(1) } my $t = 0; for my $i (1 .. $n) { my $c = sub ($x) { return $x + 1 }; $t += m1($c) + m1( sub ($x) { return $x } ) } say $t;' ],
    [ 'use integer on strings' => 'my $t = 0; for my $i (1 .. $n) { my ( $x, $y ) = ( "ab$i", "  " ); use integer; $t += length( $x | $y ) } say $t;' ],
    [ 'sort by a sub'       => 'my %v = ( a => 3, b => 1, c => 2 ); my $t = ""; for my $i (1 .. $n) { my @k = sort { $v{$a} <=> $v{$b} } keys %v; $t = "@k" } say $t;' ],
    # objects
    [ 'an object'           => $P . 'my $t = 0; for my $i (1 .. $n) { my $o = P->new( n => "p$i" ); $o->add("q$i")->add("r"); $t += length( $o->n ) + $o->c } say $t;' ],
    [ 'a blessed hash'      => 'package Q; sub new ($c, %a) { return bless { %a, l => [] }, $c } sub v ($s) { return $s->{v} } package main; my $t = 0; for my $i (1 .. $n) { my $o = Q->new( v => "x$i" ); push $o->{l}->@*, $i; $t += length $o->v } say $t;' ],
    [ 'a class named at run time' => 'my $t = ""; for my $i (1 .. $n) { my $o = bless {}, "K$i"; my $p = bless [], ref $o; $t = ref($p) . ref($o) } say $t; my $q = bless [], "L$n"; say ref $q;' ],
    [ 'a class given again'  => 'my $o = {}; my @r; for my $i (1 .. $n) { shift @r if @r > 2; push @r, ref $o; bless $o, "K$i" } say "@r ", ref $o;' ],
    [ 'each'                => 'my $t = 0; for my $i (1 .. $n) { my %h = map { ( "k$_" => "v$i" ) } 1 .. 3; while ( my ( $k, $v ) = each %h ) { $t += length "$k$v" } } say $t;' ],
    [ 'utf8::encode, utf8::decode' => 'my $t = 0; for my $i (1 .. $n) { my $s = "x$i"; utf8::encode($s); utf8::decode($s); $t += length $s } say $t;' ],
    [ 'warn'                => 'for my $i (1 .. $n) { warn "w$i\n" } say 1;' ],
    [ 'mkdir and chdir'     => 'my $t = 0; for my $i (1 .. $n) { my $d = "/" x ( 1 + $i % 2 ); $t++ if mkdir $d; $t++ if chdir "." . $d } say $t;' ],
    # references to variables and elements
    [ 'a scalar reference'  => 'my $t = 0; for my $i (1 .. $n) { my $s = "x$i"; my $r = \$s; $$r .= "y"; $t += length $s } say $t;' ],
    [ 'array and hash references' => 'my $t = 0; for my $i (1 .. $n) { my @a = ( "x$i" ); my %h = ( a => 1 ); my ( $r, $q ) = ( \@a, \%h ); push @$r, "z"; $q->{b} = "w$i"; $t += @a + keys %h } say $t;' ],
    [ 'local'               => 'our $g = "g"; our %c = ( k => "v" . $n ); sub f { return length "$g$c{k}" } my $t = 0; for my $i (1 .. $n) { local $g = "l$i"; local $c{k} = "m$i"; $t += f() } say $t, $g;' ],
    [ 'a match'             => 'my $t = 0; for my $i (1 .. $n) { my $s = "ab$i"; if ( $s =~ /([a-z]+)(\d)/ ) { $t += length "$1$2" } my ( $x, $y ) = $s =~ /(a)(b)/; $t += length "$x$y"; $s =~ s/b/c/; $t++ if $s =~ /c/ } say $t;' ],
    # dies
    [ 'eval and die'        => 'sub f ($i, $r) { my @l = ( "y$i", $r ); die "e$i\n" if $i % 2; return \@l } my $t = 0; for my $i (1 .. $n) { my $r = [ "x$i" ]; eval { my @k = ( "z$i" ); $t += f( "$i", $r )->@* + @k; }; $t += length $@ } say $t;' ],
    [ 'die of an object'    => 'my $t = 0; for my $i (1 .. $n) { eval { die { code => "c$i" } }; $t += length $@->{code} } say $t;' ],
    [ 'try and catch'       => 'use feature "try"; no warnings; sub f ($i) { my $l = [ "x$i" ]; die "no$i\n" if $i % 2; return $l } my $t = 0; for my $i (1 .. $n) { try { my $l = f($i); $t += length $l->[0] } catch ($e) { $t += length $e } } say $t;' ],
);

# STILL HELD: what the program can reach stays, whatever is freed around it.
my @KEPT = (
    [ 'an element outlives its array' => 'my @k; for my $i (1 .. $n) { my @a = ( [ "x$i" ], [ "y$i" ] ); push @k, $a[1] } say join ",", map { $_->[0] } @k[ 0 .. 4 ];' ],
    [ 'a reference to an element outlives its array' => 'my @k; for my $i (1 .. $n) { my @a = ( "x$i", "y$i" ); push @k, \$a[0] } say join ",", map { $$_ } @k[ 0 .. 4 ];' ],
    [ 'one emptied in the callee' => 'our @g; sub f ($x) { @g = (); my @x = ( "n1", "n2" ); return "$x@x" } for my $i (1 .. $n) { @g = ( "g$i" ); my $s = f( $g[0] ); say $s if $i == $n }' ],
    [ 'a list read as it is written' => 'my @a = ( 1 .. 3 ); for my $i (1 .. $n) { @a = ( @a[ 1, 2 ], "x$i" ) } say "@a"; my %h = ( a => "b" . $n ); %h = ( %h, c => $h{a} ); say join ",", map { "$_$h{$_}" } sort keys %h;' ],
    [ 'itself through itself' => 'my $r = { v => "a" . $n }; $r = { p => $r, v => "b" } for 1 .. 5; $r = $r->{p} while $r->{p}; say $r->{v}; my @l = ( [ [ "in" . $n ] ] ); @l = $l[0][0]->@*; say "@l";' ],
    [ 'a swap'      => 'my ( $x, $y ) = ( [ "x" . $n ], [ "y" . $n ] ); for (1 .. 5) { ( $x, $y ) = ( $y, $x ) } say $x->[0], $y->[0]; my @a = ( [ "p" . $n ], [ "q" . $n ] ); @a[ 0, 1 ] = @a[ 1, 0 ]; say $a[0][0], $a[1][0];' ],
    [ 'closures kept' => 'my @c; for my $i (1 .. $n) { my $l = ["a$i"]; push @c, sub { push @$l, "b"; return "@$l" } } $_->() for @c; say $c[1]->(), $c[4]->();' ],
    [ 'objects kept' => $P . 'my @p; for my $i (1 .. $n) { push @p, P->new( n => "p$i" )->add("z$i") } say $p[0]->n, $p[4]->n, $p[2]->c;' ],
);

for my $case ( ( map { [ @$_, 1 ] } @PROGRAMS ), @KEPT ) {
    my ( $name, $src, $freed ) = @$case;
    next if $ENV{ONLY} && $name !~ /$ENV{ONLY}/;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh 'use v5.42; no warnings; my $n = 0 + $ENV{T2_N}; ', $src, "\n";
    close $fh;
    my $ll = eval { Chalk::CodeGen::Harness::TapDiff->ll_of($pl) };
    ok( $ll, "$name: lowered" ) or do { diag $@; next };
    my ( $perl ) = ran( "$^X $pl", 120 );
    my ( $out, $many ) = ran( "$LLI $ll", 120 );
    is( $out, $perl, "$name: as perl" );
    next unless $freed;
    ok( scalar( keys %$many ), '...and what is left was counted' );
    my ( undef, $few ) = ran( "$LLI $ll", 20 );
    is( join( ' ', map { my $d = $many->{$_} - ( $few->{$_} // 0 ); $d ? "$_ $d" : () } sort keys %$many ), '', '...and 100 more passes leave no more blocks' );
}

done_testing;
