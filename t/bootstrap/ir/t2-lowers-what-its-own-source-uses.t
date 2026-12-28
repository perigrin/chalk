# ABOUTME: Things T2's own source uses, each found by lowering T2 with T2: tr///d, a class past ASCII,
# ABOUTME: pack 'd>' and unpack 'H16', utf8::encode, a pattern matching a backslash and a G.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::LLI;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

my %case = (
    'tr///d, whole, partly mapped, and with /r' => <<'P',
sub a ($s) { my $n = $s =~ tr/0//d; return "$n:$s" }
sub b2 ($s) { my $n = $s =~ tr/a-c/xy/d; return "$n:$s" }
sub c ($s) { return $s =~ tr/abc/X/dr }
print join( ",", a("-0 0+"), a("00"), a(""), a("zz"), b2("aabbccdd"), b2("c"), c("cabbage") ), "\n";
P
    'a character class past ASCII, of byte strings' => <<'P',
sub f ($s) { return join '', $s =~ /[^\x00-\xff]/ ? 1 : 0, $s =~ /[\x80-\xff]/ ? 1 : 0, $s =~ /[^a\xe9]/ ? 1 : 0, $s =~ /\A[\x70-\x90]+\z/ ? 1 : 0, $s =~ /\xe9/ ? 1 : 0 }
my $e = chr 233; my $h = chr 0x85;
print join( ",", f("abc"), f($e), f("a$e"), f("p$h"), f("") ), "\n";
P
    'the same, of decoded strings' => <<'P',
sub f ($s) { utf8::decode($s); return join '', $s =~ /[^\x00-\xff]/ ? 1 : 0, $s =~ /[\x80-\xe8]/ ? 1 : 0, $s =~ /\xe9/ ? 1 : 0, $s =~ /[\x{e0}-\x{200}]/ ? 1 : 0, $s =~ /[\x{100}-\x{200}]/ ? 1 : 0 }
print join( ",", f("abc"), f("\xc3\xa9"), f("a\xc2\x85") ), "\n";
P
    'pack \'d>\' and unpack \'H\'' => <<'P',
sub h ($v) { return uc unpack( 'H16', pack( 'd>', 0 + $v ) ) }
print join( ",", map { h($_) } 0, 1.5, -2, 1e308, 0.1 ), "\n";
sub g ($s) { return join "|", unpack( 'H*', $s ), scalar( unpack 'H3', $s ), unpack( 'H16', $s ), unpack( 'H', $s ) }
print g("\x01\xab\xff"), " ", g("a"), "\n";
P
    'utf8::encode, in place, of a string, a number, an element' => <<'P',
sub e ($s) { utf8::encode($s); return length($s) . ":" . join ".", map { ord } split //, $s }
sub t ($s) { utf8::decode($s); utf8::encode($s); return length $s }
sub u ($s) { utf8::encode($s); utf8::decode($s); return $s eq "\xe9" ? 1 : 0 }
my @l = ( "a\xe9", 5 ); utf8::encode($_) for @l; my %h = ( k => "\xff" ); utf8::encode( $h{k} );
print join( ",", e("a\xe9\x80"), e(""), e(12), t("\xc3\xa9"), u("\xe9"), length $l[0], $l[1] + 1, length $h{k} ), "\n";
P
    'a pattern of a backslash and a G is no \G' => <<'P',
my @p = ( { p => 'a\Gb' }, { p => 'ab' } );
sub f ($h) { return ( $h->{p} // '' ) =~ /\\G/ ? 1 : 0 }
print join( ",", map { f($_) } @p ), "\n";
P
    'the same beside a \G' => <<'P',
my $s = "aab"; $s =~ /a/g; print $s =~ /\Gab/ ? 1 : 0; my $t = "x\\Gy"; print $t =~ /\\G/ ? 1 : 0, $t =~ /\\\\G/ ? 1 : 0; print "\n";
P
    '__SUB__ in a named sub, and in an anonymous one that captures nothing' => <<'P',
sub fact ($n) { return $n < 2 ? 1 : $n * __SUB__->( $n - 1 ) }
sub up { my ( $n, @r ) = @_; return @r if !$n; return __SUB__->( $n - 1, @r, $n ) }
sub flat ($x) { my $f = sub ($y) { return map { ref $_ ? __SUB__->($_) : $_ } @$y }; my @l = $f->($x); return "@l" }
my $k = 3; my $c = sub ($n) { return $n < 1 ? $k : 1 + __SUB__->( $n - 1 ) };
print fact(5), " ", join( ",", up(3) ), " ", scalar( my @u = up(2) ), " ", flat( [ 1, [ 2, [ 3 ] ], 4 ] ), " ", $c->(4), "\n";
my $s = eval { my $f = sub ($a) { die "x$a\n" if $a == 0; return __SUB__->( $a - 1 ) }; $f->(2); 1 } ? "" : $@; print $s;
P
    'the same, called in a grep of its own' => <<'P',
sub anyof ($n, $seen) { my $r = sub ($n, $seen = {}) { return 0 if $seen->{$n}++; return !!grep { $_ == 9 || $_ > 3 && $_ < 9 && __SUB__->( $_ + 1, $seen ) } $n, $n + 1 }; return $r->($n) ? 1 : 0 } print anyof(1,{}), anyof(5,{}), anyof(20,{}), "\n";
P
    'an array field whose elements a closure writes through @_' => <<'P',
use v5.42; use experimental 'class';
class C { field @a = ( 1, 2, 3 ); field $n = 9;
  method all { return "@a|$n" }
  method go ($c) { my $w = sub { $_ *= 2 for @_; $_[0] .= "x" if @_; return scalar @_ }; my $r = $w->(@a); $w->( $n, $c ? @a : () ); return $r . $a[0] }
  method each1 ($h) { $h->($_) for $h ? @a : (); return "@a" }
  method sum { my $t = 0; my $s = sub { $t += $_[0]; $_[0] = 0; return }; $s->($_) for @a; return "$t @a" } }
my $c = C->new; print $c->go(0), " ", $c->all, "\n"; $c = C->new; print $c->each1( sub { $_[0] += 5 } ), " ", $c->all, "\n";
$c = C->new; print $c->sum, " ", $c->all, "\n";
P
    'the same, in a foreach over it or nothing' => <<'P',
use v5.42; use experimental 'class';
class C { field @a = ( 1, 2, 3 );
  method all { return "@a" }
  method each1 ($h) { $h->($_) for $h ? @a : (); return "@a" }
  method some ($c) { my @r; my $h = sub { push @r, $_[0]; return }; $h->($_) for $c ? @a : (); return "@r" } }
my $c = C->new; print $c->some(1), "|", $c->some(0), "|", $c->each1( sub { $_[0] += 5 } ), "|", $c->all, "\n";
P
    'an s///r reading its own capture, of a value not known a string' => <<'P',
use v5.42; use experimental 'class';
class M { field $v :param; field $o :param; method v { return $v } method o { return $o } }
sub out ($w) { die "$w\n" }
sub io ($mode) {
    my $m = $mode->o eq 'Constant' ? ( $mode->v // '' ) =~ s/\A(<|>|>>|\+>)\s*:raw\z/$1/r : '';
    my $h;
    out('x') if $mode->o eq 'Constant' && !defined $mode->v;
    if ( $m eq '<' ) { $h = 1 } elsif ( $m eq '>' || $m eq '>>' ) { $h = 2 }
    return "$m" . ( $h // 0 );
}
print join( ",", map { io( M->new( v => $_, o => 'Constant' ) ) } '<:raw', '>', '+> :raw' ), io( M->new( v => 1, o => 'X' ) ), "\n";
P
    'a variable a signature closure takes, in a program where another sub writes @_' => <<'P',
sub inc { $_[0]++; return }
sub nn ($n, $r) {
  my $q = sub ($x, $y) { return $x == $y ? 1 : 0 };
  my ( $a, $i ) = @$n;
  return 0 unless $q->( $a, $r );
  return !grep { !$q->( $_, $a ) } $a, $i;
}
my $v = 3; inc($v); print nn( [ 4, 4 ], $v ), nn( [ 4, 5 ], 4 ), nn( [ 5, 5 ], 4 ) || 0, "\n";
P
    'closures that do write their @_' => <<'P',
sub inc { $_[0]++; return }
sub f ($n) { my $q = sub { $_[0]++; return $_[0] }; my $x = $n; my $r = $q->($x); my @a = ( 1, 2 ); $q->($_) for @a; $q->( $a[0] ); return "$r $x @a" }
sub g ($n) { my $h = sub { inc( $_[0] ); return $_[0] }; my $x = $n; $h->($x); return $x }
sub k ($n) { my $h = sub { return &inc }; my $x = $n; $h->($x); return $x }
sub m1 ($n) { my $h = $n ? sub { $_[0] = 9; return } : sub { return }; my $x = $n; $h->($x); return $x }
print join( "|", f(3), g(3), k(3), m1(1), m1(0) ), "\n";
P
    'utf8::encode and decode of an element of @_' => <<'P',
sub inc { $_[0]++; return }
sub e { utf8::encode( $_[0] ); return } sub d { return utf8::decode( $_[0] ) ? 1 : 0 }
sub t ($n) { my ( $x, $y ) = @$n; e($x); my $l = length $x; d($y); $l .= length $y; return $l . length $x }
my $v = "\xe9"; e($v); my @a = ( "\xe9", "\xc3\xa9" ); e($_) for @a;
print length $v, t( [ "\xe9", "\xc3\xa9" ] ), " @{[ map { length } @a ]}\n";
P
    'splice in scalar context: the last one taken' => <<'P',
sub f ( $k, @a ) { my $d = $k ? ( splice @a, 1, 1 ) : undef; return ( $d // 'u' ) . "@a" }
sub g (@a) { my $x = splice @a, 1, 2; my $y = splice( @a, 0, 0 ); return ( $x // 'u' ) . ( $y // 'u' ) . "@a" }
print join( "|", f( 1, 4, 5, 6 ), f( 0, 4, 5 ), f( 1, 4 ), g( 1 .. 5 ), g(1) ), "\n";
P
    'splice in a list, in map' => <<'P',
sub h (@a) { splice @a, 1, 1; my @r = splice @a, 0, 1; my ($p) = splice @a, 0, 1; my $l = ( splice @a, 0 ) // "u"; return "@r$p$l@a" } my @q = map { scalar splice( @{ [ $_, 8 ] }, 0, 1 ) } 1, 2;
print h( 1 .. 6 ), "@q\n";
P
    'splice, grep and a count in a loop' => <<'P',
sub f ($o, @x) {
  my $s = '';
  for my $a (@x) {
    my @in = $a->@*;
    my @t = splice @in, 0, $o;
    my @agg = grep { ref($_) && $_->[0] eq 'L' } @t;
    $s .= @agg . "@in";
  }
  return $s;
}
print f( 1, [ [ 'L', '$' ], 1 ], [3] ), "\n";
P
    'an eval over a loop over splices and greps, its variable $a' => <<'P',
sub f ($o, @x) {
  my $ok = eval {
      my @lists = grep { ref $_ } @x;
      for my $a (@lists) {
          my @in = $a->@*;
          my @t = splice @in, 0, $o;
          my @agg = grep { ref($_) && ( $_->[0] eq 'L' && ( $_->[1] // '' ) =~ /\A[\@%]\z/ || $_->[0] =~ /\A(?:A|H)\z/ && ( $_->[1] ? $_->[2] // '' : '' ) ne '$' ) } @t;
          die "one\n" if @agg && $a->[3];
          die "two\n" if ( grep { ref($_) && $_->[0] eq 'L' } @t ) && grep { ref($_) && ( $_->[1] || $_->[2] ) && !$_->[3] } @in;
      }
      1 };
  return $ok ? 'ok' : $@;
}
print f( 1, [ [ 'L', '$' ], [ 'L', 1 ] ], 3 ), f( 1, [ ['A'], 1, 2, 3 ] ), "\n";
P
    'the same, its variable no $a' => <<'P',
sub f ($o, @x) {
  my $ok = eval {
      my @lists = grep { ref $_ } @x;
      for my $q (@lists) {
          my @in = $q->@*;
          my @t = splice @in, 0, $o;
          my @agg = grep { ref($_) && ( $_->[0] eq 'L' && ( $_->[1] // '' ) =~ /\A[\@%]\z/ || $_->[0] =~ /\A(?:A|H)\z/ && ( $_->[1] ? $_->[2] // '' : '' ) ne '$' ) } @t;
          die "one\n" if @agg && $q->[3];
          die "two\n" if ( grep { ref($_) && $_->[0] eq 'L' } @t ) && grep { ref($_) && ( $_->[1] || $_->[2] ) && !$_->[3] } @in;
      }
      1 };
  return $ok ? 'ok' : $@;
}
print f( 1, [ [ 'L', '$' ], [ 'L', 1 ] ], 3 ), f( 1, [ ['A'], 1, 2, 3 ] ), "\n";
P
    'an eval giving a count of a grep of a splice' => <<'P',
sub f (@x) { my $n = eval { my @t = splice @x, 0, 2; my @g = grep { ref $_ && $_->[0] eq 'L' } @t; scalar @g }; return $n }
print f( ['L'], 2 ), f( [0], 2 ), "\n";
P
    'an eval giving a count of a grep of a copy' => <<'P',
sub f (@x) { my $n = eval { my @t = @x; my @g = grep { ref $_ && $_->[0] eq 'L' } @t; scalar @g }; return $n }
print f( ['L'], 2 ), f( [0], 2 ), "\n";
P
    'an eval giving a count of a grep of a map' => <<'P',
sub f (@x) { my $n = eval { my @t = map { ref $_ ? $_ : 1 } @x; my @g = grep { ref $_ && $_->[0] eq 'L' } @t; scalar @g }; return $n }
print f( ['L'], 2 ), f( [0], 2 ), "\n";
P
    'an eval copying @$x and %$x, where $x may be no reference' => <<'P',
sub f ($a) { my $n = ''; my $ok = eval { my @in = $a->@*; $n .= 'c'; my @g = grep { ref $_ || $_ > 1 } @in; $n .= "@g"; 1 }; return $n . ( $ok // $@ ) }
sub g ($h) { my $n = ''; my $ok = eval { my %in = $h->%*; $n .= 'c'; for my $k ( sort keys %in ) { $n .= $k if $k ne 'b' && $in{$k} } 1 }; return $n . ( $ok // $@ ) }
print f( [ 1, 2 ] ), f(undef), f(5), f( {} ), "\n", g( { a => 1, b => 2, c => 0 } ), g(undef), g(7), g( [] ), "\n";
P
    'an eval giving a map' => <<'P',
sub f ( $o, @t ) { my $s = ''; my $ok = eval { my @a = grep { ref($_) && $_->[0] eq 'L' } @t; $s .= @a; 1 }; $s .= $ok // $@; return $s }
sub g (@t) { local $@ = 'was'; my @l = eval { map { $_->[0] } @t }; return "@l" . ( $@ // 'u' ) }
print f( 1, ['L'], [0], 3 ), g( [1], [2] ), "\n";
P
    'an eval over a grep with a match' => <<'P',
sub f ( $o, @t ) { my $s = ''; my $ok = eval { my @agg = grep { ref($_) && ( $_->[0] eq 'L' && ( $_->[1] // '' ) =~ /x/ ) } @t; $s .= @agg; 1 }; return $s . ( $ok // $@ ) }
print f( 1, [ 'L', 'x' ], ['L'], 3 ), "\n";
P
    'an eval over a loop of greps' => <<'P',
sub f ($c, @x) { my $s = ""; my $ok = eval { for my $a (@x) { my @in = $a->@*; my @g = grep { ref $_ || $_ > 1 } @in; $s .= "@g"; } 1 }; return $ok ? "ok$s" : "no" }
print f( 1, [ 1, 2 ], [3] ), "\n";
P
    'an eval over a loop whose sub reads $_' => <<'P',
our @S; sub look { push @S, $_; return length $_ }
sub f (@x) { my $s = 0; my $ok = eval { for (@x) { $s += look(); die "big\n" if $s > 5 } 1 }; return $s . ( $ok // $@ ) }
print f( 'a', 'bc' ), f('abcdef'), "@S\n";
P
    'an eval over a loop of method calls' => <<'P',
use v5.42; use feature "class"; no warnings;
use experimental "class";
class K {  field $n :param; method n { return $n } method kids { return unless $n > 1; return ( K->new( n => 1 ), K->new( n => 0 ) ) } }
sub f (@x) {
  my $s = '';
  my $ok = eval {
    for my $a (@x) {
      my @in = $a->kids;
      my @g = grep { ref($_) && $_->n > 0 } @in;
      $s .= $a->n . @g;
      die "none\n" if @g && $a->n == 3;
    }
    1 };
  return $s . ( $ok // $@ );
}
print f( K->new( n => 1 ), K->new( n => 2 ) ), f( K->new( n => 3 ) );
P
    'a loop over two variables stored in its body' => <<'P',
sub g ($n) { my ( $a, $i ) = @$n; my $s = ''; for my $e ( $a, ( $a > 1 ? $i : 5 ) ) { $s .= $e + 1 } return $s }
sub h ($n) { my ( $a, $i ) = @$n; my $s = 0; for my $e ( $a, $i ) { $a = 9; $i = 8; $s = $s * 10 + $e } return $s }
print g( [ 1, 2 ] ), g( [ 2, 3 ] ), ' ', h( [ 1, 2 ] ), "\n";
P
    'two closures holding each other, undefined in a loop' => <<'P',
sub f ( $n, $lim ) {
  my ( $merge, $fresh );
  $fresh = sub ( $x, $d ) { ref $x ? $d < $lim && $merge->( $x, $d + 1 ) : $x > 0 };
  $merge = sub ( $p, $d ) { !grep { !$fresh->( $_, $d ) } $p->@* };
  my $ok = ( grep { $_ } $n->@* ) && $merge->( $n, 0 );
  undef $_ for $merge, $fresh;
  return $ok ? 'y' : 'n';
}
print f( [ 1, [ 2, 3 ] ], 3 ), f( [ 1, [ 0 ] ], 3 ), f( [ [ [ [1] ] ] ], 1 ), "\n";
P
    'a map over a slice of a reference, in an eval' => <<'P',
sub f ( $s, $n ) { my $c = 0; my $ok = eval { for my $e ( $s->{x}->@* ) { my @m = map { $_->{nodes}->@* } $s->{b}->@[ 0 .. $e - 1 ]; $c += grep { $_ == $n } @m; die "big\n" if $c > 3 } 1 }; return "$c" . ( $ok // $@ ) }
print f( { x => [ 1, 2 ], b => [ { nodes => [ 1, 2 ] }, { nodes => [2] }, 5 ] }, 2 ), "\n";
P
    'a loop storing through a variable, an array and a slice of it' => <<'P',
sub g ( $x, @a ) { my $ok = eval { $_++ for $x, @a, @a[ 0, 1 ]; die "q\n" if $a[0] > 5; 1 }; return "$x@a" . ( $ok // $@ ) }
print g( 1, 2, 3 ), g( 1, 6, 7 );
P
    'a reference to a hash made in a loop' => <<'P',
sub keep ( $s, $r ) { push @$s, $r; return }
sub vals ($d) { return @$d }
sub f (@n) { my @s; for my $n (@n) { if ( $n > 1 ) { my %table = map { ( $_ => $n ) } vals( [ 'a', 'b' ] ); keep( \@s, \%table ) } } return join ',', map { my $h = $_; map { "$_$h->{$_}" } sort keys %$h } @s }
print f( 1, 2, 3 ), "\n";
P
    'a reference to an array a list assign fills, in a loop' => <<'P',
sub reg { return ( 1, 'x', 'y' ) }
sub cd ($r) { return $r }
sub f (@n) { my @s; for my $n (@n) { my %arg; if ( $n eq 'INC' ) { my ( $whole, @keys ) = reg(); push @keys, $n; %arg = ( whole => $whole, loaded => cd( \@keys ) ) } push @s, $arg{loaded} // [0] } return join '|', map { "@$_" } @s }
print f( 'INC', 'x', 'INC' ), "\n";
P
    'references to arrays and hashes made each pass' => <<'P',
sub f (@n) { my @s; for my $n (@n) { my @k = ( $n, 1 ); push @k, 2 if $n > 1; push @s, \@k; my %h = ( a => $n ); $h{b} = 1 if $n > 1; push @s, [ map { "$_$h{$_}" } sort keys %h ]; my $r = \%h; $r->{c} = 1; push @s, [ scalar keys %h ] } return join '|', map { "@$_" } @s }
sub g (@n) { my @s; for my $n (@n) { my @k; if ( $n > 1 ) { @k = ( $n, $n ); push @s, \@k } push @k, 9 } my $i = 0; while ( $i++ < 2 ) { my ( $x, @r ) = ( $i, $i, 5 ); push @s, \@r } return join '|', map { "@$_" } @s }
print f( 1, 2 ), "\n", g( 1, 2, 3 ), "\n";
P
    'a loop over a grep, its variable read in an eval' => <<'P',
use v5.42; use feature 'class'; no warnings;
class N { field $op :param; field $c :reader = []; method op { return $op } method add ($x) { push @$c, $x; return } }
sub ty ( $b, $n ) { die "no\n" if $n->op eq 'Bad'; return $n->op eq 'Phi' ? 'P' : 'S' }
sub only ( $b, $n, $what, %o ) {
  my $s = '';
  for my $u ( grep { ref $_ } ( $n->c // [] )->@* ) {
    my $op = $u->op;
    next if $op eq 'Phi' && ( ( eval { ty( $b, $u ) } // '' ) eq 'P' );
    $s .= $op;
  }
  return $s;
}
my $n = N->new( op => 'x' ); $n->add( N->new( op => $_ ) ) for qw(Phi Call Bad Add); $n->add(3);
print only( {}, $n, 0 ), "\n";
P
    'an elsif declaring two variables from a call' => <<'P',
sub parts ($p) { return if $p eq 'q'; return ( $p, [ 1, 2 ] ) }
sub f ( $pat, $x ) {
  my $fn; $fn = 'awk' if $pat eq ' ';
  my @lit;
  if ( $pat eq 'c' ) { $fn = 'c' }
  elsif ( !$fn && ( my ( $cp, $lits ) = parts($pat) ) ) {
    @lit = map { $_ + 1 } @$lits;
    $fn = $cp . @lit;
  }
  die "none\n" unless $fn;
  return "$fn@lit";
}
print f( ' ', 1 ), f( 'c', 1 ), f( 'z', 1 ), eval { f( 'q', 1 ) } // $@;
P
    'an if declaring two variables from a call, after an and' => <<'P',
sub parts ($p) { return if $p eq 'q'; return ( $p, [ 1, 2 ] ) }
sub f ( $pat ) { if ( my ( $cp, $lits ) = parts($pat) ) { return $cp . scalar @$lits } return 'n' }
sub g ( $pat, $n ) { if ( !$n && ( my ( $cp, $lits ) = parts($pat) ) ) { return $cp . scalar @$lits } return 'n' }
print f('z'), f('q'), g( 'z', 0 ), g( 'z', 1 ), "\n";
P
    'the same, read in the else' => <<'P',
sub parts ($p) { return if $p eq 'q'; return ( $p, 5 ) }
sub h ( $pat, $n ) { if ( !$n && ( my ( $c, $l ) = parts($pat) ) ) { return "$c$l" } else { return ( $c // 'u' ) . ( $l // 'v' ) } }
print h( 'z', 0 ), h( 'z', 1 ), h( 'q', 0 ), "\n";
P
    'the same, in a loop, and assigned' => <<'P',
sub two ($p) { return ( $p, 5 ) }
sub f ($n) { my $s = ''; for my $i ( 0 .. $n ) { $i && ( my ( $c, $l ) = two($i) ); $s .= ( $c // 'u' ) . ( $l // 'v' ) } return $s }
sub g ($n) { my ( $c, $l ) = ( 1, 2 ); $n && ( ( $c, $l ) = two($n) ); return "$c$l" }
sub h ($n) { my $k = ''; if ( $n ) { my ( $c, $l ) = two($n); $k = "$c$l" } my $r = $n && ( my ( $x, $y ) = two(3) ); return $k . ( $r // 'w' ) . ( $x // 'x' ) }
print f(2), g(0), g(4), h(0), h(1), "\n";
P
    'an and with a list assign of two greps' => <<'P',
sub f ( $o, @v ) { if ( $o eq 'a' && ( my ($as) = ( ( grep { $_ > 2 } @v ), ( grep { $_ > 1 } reverse @v ) ) ) ) { return "r$as" } return 'n' }
sub h ( $o, @v ) { if ( $o eq 'a' && ( my ($as) = ( ( grep { $_ > 2 } @v ), ( grep { $_ > 1 } @v ) )[0] ) ) { return "r$as" } return 'n' }
print f( 'a', 1, 2 ), f( 'a', 1 ), f( 'b', 5 ), h( 'a', 1, 2 ), h( 'a', 5, 2 ), h( 'b', 5, 2 ),"\n";
P
    'an and with a list assign of a grep in a grep' => <<'P',
sub f ( $o, @v ) { if ( $o eq 'a' && ( my ($as) = grep { $_ > 1 && grep { $_ == 5 } @v } @v ) ) { return "r$as" } return 'n' }
print f( 'a', 1, 2 ), f( 'a', 1, 5 ), f( 'b', 5 ),"\n";
P
    'an and with a list assign of a variable and an array' => <<'P',
sub f ( $o, @v ) { if ( $o && ( my ( $as, @r ) = @v ) ) { return "r$as@r" } return 'n' }
print f( 1, 1, 2 ), f( 1 ), f( 0, 5 ), "\n";
P
    'loops storing through the values of a hash, and an array reversed, in an eval' => <<'P',
sub f ( $h, @a ) {
  my $ok = eval {
    for my $r ( values %$h ) { $r //= {}; $r->{n}++ }
    for my $r ( reverse @a ) { $r .= 'x' }
    die "big\n" if @a > 2;
    1 };
  return join( ',', map { "$_$h->{$_}{n}" } sort keys %$h ) . "@a" . ( $ok // $@ );
}
print f( { a => undef, b => { n => 2 } }, 1, 2 ), f( {}, 1, 2, 3 );
P
    'a BEGIN block, in a program that calls a method by a name it computes' => <<'P',
package K { sub new { return bless {}, shift } sub up { $_[1]++; return } sub two { my ( $s, $x ) = @_; return $x . 'b' } }
our %T; BEGIN { $T{x} = 5 }
sub f ( $o, $m ) { my $x = 3; my $r = $o->$m($x); return $x . ( $r // 'u' ) }
my $k = K->new; print f( $k, 'up' ), f( $k, 'two' ), $T{x}, "\n";
P
    'a sub of six returns, arrays among them' => <<'P',
sub f (@x) { my @s; for (@x) { push @s, $_ } return map { $_ + 1 } @s if @s > 5; return map { $_ * 2 } 0 .. $s[0] if @s > 3; return () if @s == 3; return @s if @s <= 1; my @o; for (@s) { push @o, $_ . "o" } return @o } for my $k ( 1 .. 6 ) { my @r = f( 3 .. 2 + $k ); my $n = f( 3 .. 2 + $k ); my ($l) = f( 3 .. 2 + $k ); print "@r|", $n // "u", "|", $l // "u", "\n" }
P
    'a list assign in an arm, another after it' => <<'P',
sub two { return ( 3, 4 ) } sub f ($c) { my ( $p, $q ) = ( $c, 2 ); if ( $c > 1 ) { if ( $c > 2 ) { ( $p, $q ) = ( 7, 8 ) } else { ( $p, $q ) = ( 9, $q ) } } if ( $c < 5 ) { my ( $x, $d ) = two(); my $y = $p // "u"; return "$y$q$x$d" } return "$p$q" } print join( " ", map { f($_) } 1, 2, 3, 6 ), "\n";
P
    'the same, of a variable a reference is taken of' => <<'P',
sub two { return ( 3, 4 ) } sub f ($c) { my ( $p, $q ) = ( $c, 2 ); my $r = \$p; if ( $c > 1 ) { ( $p, $q ) = ( 7, 8 ) } my ( $x, $d ) = two(); my $y = $p // "u"; return "$y$q$x$d$$r" } print join( " ", map { f($_) } 1, 2, 3 ), "\n";
P
    'a store by reference between two list assigns' => <<'P',
sub two { return ( 3, 4 ) } sub f ($c) { my ( $p, $q ) = ( $c, 2 ); my $r = \$p; $$r = 5; my ( $x, $d ) = two(); my $y = $p // "u"; return "$y$q$x$d" } print f(1), "\n";
P
    'a store between two list assigns' => <<'P',
sub two { return ( 3, 4 ) } sub f ($c) { my ( $p, $q ) = ( $c, 2 ); my $r = \$p; $p = 6; my ( $x, $d ) = two(); my $y = $p // "u"; return "$y$q$x$d$$r" } print f(1), "\n";
P
    'a regex and a sort block, in a program that calls a method by a name it computes' => <<'P',
package K { sub new { return bless {}, shift } sub up { $_[1]++; return } sub two { my ( $s, $x ) = @_; return $x . 'b' } }
sub f ( $o, $m ) { my $x = 3; my $r = $o->$m($x); return $x . ( $r // 'u' ) }
my $k = K->new; my @l = sort { $b cmp $a } f( $k, 'up' ), f( $k, 'two' ); print "@l", ( $l[0] =~ /\A(?:4|3)u|b+\z/ ? 'y' : 'n' ), "\n";
P
    'a map block whose later items are calls' => <<'P',
package K { sub new { return bless {}, shift } sub a { return ( 7, 8 ) } sub b { my @m = ( 5, 6, 4 ); return @m } } my @k = ( K->new, K->new ); my %h = map { ( x => $_->b ) } @k; my @r = map { ( [ $_->b ], scalar( $_->b ), $_->a ) } @k; print join( ",", map { $_, $h{$_} } sort keys %h ), "|", scalar(@r), $r[1], $r[-1], "\n"; sub g { return ( 1, 2 ) } my @z = map { ( g(), g(), K->a ) } 1, 2; print "@z\n";
P
    'a walk of a choice of a map of two calls' => <<'P',
use v5.42; use feature 'class'; no warnings;
class C { field @s; field %m; method add ($n) { push @s, $n; $m{$n} = $n; return } method subs { return @s } method meths { return map { $m{$_} } sort keys %m } }
class M { field @c; method add ($c) { push @c, $c; return } method classes { return @c } }
sub all ( $mop, $r ) { my @n = ($r); for my $s ( $mop ? map { ( $_->subs, $_->meths ) } $mop->classes : () ) { push @n, "<$s>" if $s } return @n }
my $m = M->new; my $a = C->new; my $b = C->new; $a->add('x'); $a->add('y'); $m->add($a); $m->add($b);
my @r = all( $m, 1 ); print "@r\n"; my @q = all( undef, 2 ); print "@q\n";
P
    'a choice of a call on an element, walked and listed' => <<'P',
package K { sub new { return bless {}, shift } sub a { return ( 7, 8 ) } sub b { my @m = ( 5, 6, 4 ); return @m } } my $k = K->new; my @k = ( $k, $k ); my $c = @ARGV ? 0 : 1; for my $s ( $c ? $k[0]->b : () ) { print $s } for my $s ( $c ? $k[1]->a : $k[0]->b ) { print $s } my @r = ( 1, $c ? $k[0]->b : (), 2 ); my $n = $c ? $k[0]->b : 0; my $j = join ",", $c ? $k[0]->b : (); my $l = [ $c ? $k[0]->b : () ]; print "|@r|$n|$j|@$l\n";
P
    'a hash field first read in a loop test, then written' => <<'P',
use v5.42; use feature "class"; no warnings;
class S { field $n = 4; field %d; method go ($k) { while ( $k && !defined $d{$k} ) { $k = 0 } $d{5} = 1; return 1 } method show { return join ",", %d } } my $s = S->new; $s->go(3); print $s->show, "\n";
P
    'a depth table in a hash field, filled from the end' => <<'P',
use v5.42; use feature "class"; no warnings;
class S { field $n :param; field %i; field %d; ADJUST { $self->go(3) } method go ($k) { my @up; while ( $k && !defined $d{$k} ) { push @up, $k; $k = $k - 1 } my $x = $k ? $d{$k} : -1; $d{$_} = ++$x for reverse @up; return $x } method show { return join ",", ( map { "$_=$d{$_}" } sort keys %d ) } } print S->new( n => 4 )->show, "\n";
P
    'an array field first read in a loop test' => <<'P',
use v5.42; use feature "class"; no warnings;
class S { field @l; field $n = 3; method go ($k) { while ( $k && !defined $l[$k] ) { $k = 0 } push @l, 4; my $r = $k || $n; $n = 9; my $q = ( $k // $n ) + 1; return "$r $q $n @l" } } my $s = S->new; print $s->go(3), "|", $s->go(0), "\n";
P
    'a hash field first read in an or, then written' => <<'P',
use v5.42; use feature "class"; no warnings;
class S { field %d; field $n; method go ($k) { my $r = ( $k || $d{x} ) . "z"; $d{x} = 5; my $t = ( $k && $n ); $n = 6; return "$r $d{x} $n" } } my $s = S->new; print $s->go(3), "|", $s->go(0), "\n";
P
    'pos of a new item each pass, and after a store' => <<'P',
for my $n ( 1, 2 ) { for my $line ( split /;/, "ab cd;ef" ) { print pos($line) // "u", " "; while ( $line =~ /([a-z])/g ) { print $1, pos($line), " " } $line =~ /\w/g; print pos($line), "|"; $line = "zz"; print pos($line) // "u", "\n" } }
P
    'pos set, read and moved, the item kept' => <<'P',
my @p; for my $line ( split /;/, "ab c;de" ) { pos($line) = 1; $line =~ /\G(.)/g; print $1, pos($line) // "u", "\n"; pos($line) = 0; my $c = 0; while ( $line =~ /\G([a-z ])/gc ) { $c++ } print "$c ", pos($line), "\n"; push @p, $line; $line .= "x"; print pos($line) // "u", "\n" } print "@p\n";
P
    'a defined-or read in two branches of a loop, one of them a next' => <<'P',
sub f (@w) { my $o = ""; my $b; while ( defined( my $g = shift @w ) ) { my @m; for my $n (@$g) { next if $n->{z}; $b = 1 if ( $n->{k} // "" ) eq "m"; push @m, $n->{n} // next } push @m, "b" if $b; $o .= "@m" } return $o } print f( [ { k => "m" }, { n => 5 } ], [ { n => 6, k => "m" } ] ), "\n";
P
    'a value picked by defined-or and used past a next, in a loop in a loop' => <<'P',
use v5.42; our (%REFUSED_CALLED, %CALLED); sub _wire_nodes ($m) { return ( $m->{nodes} // [] )->@* }
sub _reachable_methods ($methods, $classes = {}, $refused = {}) {
    %REFUSED_CALLED = ();
    %CALLED = ();
    # SURE: the program's own graphs, and what a sure graph calls by name, by a
    # named class's method, or lifts. A method call on an unknown invocant only
    # MAY reach a sub of its name: loaded, but never reason to refuse.
    my %sure = map { $_ => 1 } grep { !defined $methods->{$_}{module} } keys $methods->%*;
    my %seen = %sure;
    my @work = keys %seen;
    my %by_sub;
    for my $name (keys %$methods) {
        my ($sub) = $name =~ /::(\w+)\z/ or next;
        push $by_sub{$sub}->@*, $name;
    }
    # A CALL OF A METHOD NAMED BY A VALUE (`$self->$how(...)`) may run any sub
    # whose name a string in running code spells: loaded once there is one.
    my ( $by_value, %spelled );
    while (defined( my $g = shift @work )) {
        my ( @sure, @maybe );
        my %by_id = map { ( $_->{id} // '' ) => $_ } _wire_nodes( $methods->{$g} );
        for my $n ( _wire_nodes( $methods->{$g} ) ) {
            # A REFERENCE TO A NAMED SUB (`\&M::f`) may be called through: it
            # runs as surely as a call by its name (a refused one refuses).
            if ( ( $n->{op} // '' ) eq 'Constant' && ( $n->{fields}{const_type} // '' ) eq 'code' && defined( my $q = $n->{fields}{value} ) ) {
                die "GAP: $q, which the program takes a reference to, is refused in its module: $refused->{$q}\n"
                    if $sure{$g} && defined $refused->{$q};
                push @sure, $q;
                next;
            }
            $spelled{ $n->{fields}{value} } = 1
                if ( $n->{op} // '' ) eq 'Constant' && ( $n->{fields}{const_type} // '' ) eq 'string' && $by_sub{ $n->{fields}{value} // '' };
            next unless ( $n->{op} // '' ) eq 'Call';
            my $f    = $n->{fields} // {};
            $by_value = 1 if ( $f->{dispatch_kind} // '' ) eq 'dynamic_method';
            my $name = $f->{name} // next;
            # A METHOD CALL ON A NAMED CLASS dispatches through that class's
            # chain; the first sub of the name there is the one it runs.
            my $hit;
            if ( ( $f->{dispatch_kind} // '' ) eq 'method' && defined( my $c = $f->{class_name} ) ) {
                my %walked;
                while ( defined $c && !$walked{$c}++ ) {
                    my $k = "${c}::$name";
                    if ( $methods->{$k} || $refused->{$k} ) { $hit = $k; last }
                    $c = ( $classes->{$c} // {} )->{parent};
                }
            }
            my $runs = $hit // ( ( $f->{dispatch_kind} // '' ) eq 'direct' ? $name : undef );
            # A REFUSED MODULE SUB a sure graph runs (wire `refused`): the
            # program cannot be compiled without it -- say why, in its words.
            die "GAP: $runs, which the program calls, is refused in its module: $refused->{$runs}\n"
                if $sure{$g} && defined $runs && defined $refused->{$runs};
            # A METHOD CALL OF NO CLASS KNOWN HERE may run a refused sub of its
            # name in one of the program's own packages (not a followed
            # module's): perl would run it, so say why it cannot be compiled.
            if ( $sure{$g} && !defined $runs && ( $f->{dispatch_kind} // '' ) eq 'method' ) {
                my $short = $name =~ s/\A.*:://r;
                my ($own) = $g =~ /\A(.*)::/;
                for my $r ( sort grep { /::\Q$short\E\z/ } keys $refused->%* ) {
                    my ($pkg) = $r =~ /\A(.*)::/;
                    # (or the calling sub's own package: `$class->_free` in a
                    # module's class method runs that module's _free)
                    die "GAP: a method call that may run $r, which is refused in its module: $refused->{$r}\n"
                        if $pkg eq ( $own // '' )
                        || grep { /\A\Q$pkg\E::\w+\z/ && !defined $methods->{$_}{module} } keys $methods->%*;
                }
            }
            $CALLED{ $runs // $name } = 1;
            if ( defined $runs ) { push @sure, $runs }
            else { push @maybe, $name, +($by_sub{ $name =~ s/\A.*:://r } // [])->@* }
            # UNIVERSAL::can BY A NAME KNOWN HERE: the sub it names may be
            # handed back and run, so it is loaded. (A name not known here
            # reaches none: an unreached sub stays in its stash by name.)
            if ( ( $f->{dispatch_kind} // '' ) eq 'method' && $name eq 'can' && !defined $hit ) {
                my $arg = $by_id{ ( $n->{inputs} // [] )->[1] // '' } // {};
                push @maybe, +($by_sub{ $arg->{fields}{value} } // [])->@*
                    if ( $arg->{op} // '' ) eq 'Constant' && defined $arg->{fields}{value};
            }
        }
        push @maybe, map { $by_sub{$_}->@* } keys %spelled if $by_value;
        push @sure, grep { /\A\Q$g\E::__(?:ANON|SORTCMP|SUBSTREPL)__:/ } keys %$methods;
        $REFUSED_CALLED{$_} = 1 for grep { $refused->{$_} } @sure, @maybe;
        for my $k (@sure, @maybe) {
            next unless $methods->{$k};
            my $up = $sure{$g} && !$sure{$k} && grep { $_ eq $k } @sure;
            $sure{$k} = 1 if $up;
            next if $seen{$k} && !$up;
            $seen{$k} = 1;
            push @work, $k;
        }
    }
    return keys %seen;
}
my %m = ( "main::p" => { nodes => [ { id => 1, op => "Call", fields => { name => "go", dispatch_kind => "method" } } ] }, "M::go" => { module => "M", nodes => [ { id => 1, op => "Constant", fields => { const_type => "string", value => "_p" } }, { id => 2, op => "Call", fields => { dispatch_kind => "dynamic_method" } } ] }, "M::_p" => { module => "M", nodes => [] }, "M::_q" => { module => "M", nodes => [] } ); print join( " ", sort( _reachable_methods( \%m ) ) ), "\n";
P
    'pos of a foreach variable over split, after a substitution' => <<'P',
my @p; for my $line ( split /;/, "ab c;d" ) { my $n = $line =~ s/b// ? "n" : ""; pos($line) = 0; while ( pos($line) < length $line ) { if ( $line =~ /\G([a-z]+)/gc ) { push @p, $1, $n; next } $line =~ /\G\W/gc or die "x" } } print "@p\n";
P
    'a list match and a substitution of a foreach variable reset its pos' => <<'P',
for my $line ( split /;/, "aXbX;cX" ) { $line =~ /X/g; my @r = $line =~ /(\w)/g; print "@r ", pos($line) // "u"; $line =~ /X/g; $line =~ s/X/yy/; print " ", pos($line) // "u", " $line\n" }
P
    'a returned list ending in a call of a sub that returns a list, in both contexts' => <<'P',
sub g ($x) { return ( $x, $x + 1 ) } sub f ($c) { my @n; push @n, 9 if $c; return ( @n, 5, g($c) ) } my @l = f(1); my $s = f(2); print "@l $s\n"; my @m = f(0); my $z = f(0); print "@m ", $z // "u", "\n";
P
    'the same, the call giving a choice of an empty list and a longer one' => <<'P',
sub g ($x) { return $x > 1 ? () : ( $x, $x + 1 ) } sub f ($c) { return () unless $c; return ( 5, g($c) ) } my @l = f(1); my $s = f(2); print "@l ", $s // "u", "\n"; my @m = f(0); my $z = f(0); print "@m ", $z // "u", "\n";
P
    'the same, the sub called reading wantarray' => <<'P',
sub g ($x) { return wantarray ? ( $x, $x ) : $x + 7 } sub f ($c) { return () unless $c; return ( 5, g($c) ) } my @l = f(1); my $s = f(2); print "@l $s\n"; my @m = f(0); my $z = f(0); print "@m ", $z // "u", "\n";
P
    'the same, the sub called returning nothing or one value' => <<'P',
sub g ($x) { return () unless $x; return $x + 7 } sub f ($c) { return () unless $c; return ( 5, g($c) ) } my @l = f(1); my $s = f(2); print "@l $s\n"; my @m = f(0); my $z = f(0); print "@m ", $z // "u", "\n";
P
    'the same, a code value called' => <<'P',
sub g ($x) { return $x + 7 } sub f ($c) { my $h = "g"; return () unless $c; return ( 5, main->can($h)->($c) ) } my @l = f(1); my $s = f(2); print "@l $s\n"; my @m = f(0); my $z = f(0); print "@m ", $z // "u", "\n";
P
    'a pattern holding a quoted variable, matched twice, its captures assigned to a list' => <<'P',
sub v ($n) { return $ENV{NOPE} // $n } my $a = v('b'); my $s = "abcabd"; my ($x) = $s =~ /\Q$a\E(.)/; my ($y) = substr( $s, 3 ) =~ /\Q$a\E(.)/; print "$x$y\n"; if ( $s =~ /\A.\Q$a\E/ ) { print "m\n" } if ( "xb" =~ /\A.\Q$a\E/ ) { print "n\n" }
sub g ($s, $a) { my ($x, $y) = $s =~ /\Q$a\E(.)(.)/; my ( $p, $q, $r ) = ( $s =~ /\Q$a\E(.)(.)/, 7 ); return "$x$y$p$q$r\n" }
print g( "abcabd", "b" );
P
);
for my $name ( sort keys %case ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n", $case{$name};
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

# (a store through an argument that may be a literal: perl dies there, T2 has
# no way to say so yet, and gave 1)
{
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n", <<'P';
sub f { my $ok = eval { $_->[0] = 1 for @_[ 0, 1 ]; 1 }; return $ok // $@ }
print f( [], undef );
P
    close $fh;
    is +Chalk::CodeGen::Harness::TapDiff->compare($pl)->{verdict}, 'REFUSED', 'a store through a slice of @_ in an eval is refused, not wrong';
}

done_testing;
