# ABOUTME: Programs of the flow corpus whose compiled run once printed another answer than perl, silently.
# ABOUTME: Each case prints the difference; its number is the corpus program it comes from (t/corpus/flow).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

same q{224: a parameter read as a container makes the caller's variable one} => <<'EOP';
package P { sub name { return $_[0]{name} } sub at { return $_[0][2] } }
my $u; P::name($u); say ref $u; my $w; P::at($w); say ref $w, scalar @$w; my %h = (name => 5); say P::name(\%h);
EOP
same q{224: through an element, a loop, a method and a condition} => <<'EOP';
package P { sub name { return $_[0]{name} } sub two { return $_[0]{a}{b} } sub loop { my $n = 0; for my $i (1..2) { $n++ if $_[0][$i] } return $n } sub meth { return $_[0]->{k} // 'none' } sub cond { return $_[1] ? $_[0]{x} : 7 } }
my %h; P::name($h{q}); say join ',', map { "$_=" . ref $h{$_} } sort keys %h;
my $t; P::two($t); say join ',', map { "$_=" . ref $t->{$_} } sort keys %$t;
my $l; say P::loop($l); say ref $l; my $o = bless { k => 3 }, 'P'; say $o->meth; say P::meth({});
my $c; say P::cond($c, 0); say defined $c ? 'def' : 'undef'; P::cond($c, 1); say ref $c; my @a = (1); P::name($a[2]); say scalar @a;
EOP
same q{350: the element an assigning operator stores in is picked before its right side} => <<'EOP';
no warnings;
my @b = ( undef, 5, 6 ); $b[0] ||= shift @b; say "@b"; my @c = ( 1, 5, 6 ); $c[0] &&= pop @c; say "@c"; my @e = ( 1, 5, 6 ); $e[0] += shift @e; say "@e"; my @f = ( 1, 5, 6 ); $f[0] = shift @f; say "@f"; my @g = ( 1, 5, 6 ); $g[2] .= pop @g; say "@g"; my %h = (a=>undef); $h{a} //= delete $h{a}; say exists $h{a} ? 'e' : 'n';
EOP
same q{399: tied, lock and a reference make the element} => <<'EOP';
my @a = (1); my $is = tied $a[1]; say scalar @a; my @d = ( @a, 'z' ); say scalar @d; my @b = (1); lock $b[1]; say scalar @b; my %h; my $t = tied $h{x}; say exists $h{x} ? 'made' : 'not'; my $r = \$a[4]; say scalar @a;
EOP
same q{387: a foreach over a choice makes the element the choice takes} => <<'EOP';
sub go ($t) { my @a = (1); for my $x ( $t ? $a[2] : 0 ) { } return scalar @a }
say go(1), go(0);
sub wr ($t) { my @a = (1, 2); my $y = 5; for my $x ( $t ? $a[1] : $y ) { $x = 9 } return "@a $y" }
say wr(1), ' ', wr(0);
EOP
same q{387: a choice handed to a sub is the variable itself} => <<'EOP';
sub bump { $_[0]++; return } my ( $p, $q, @a ) = ( 1, 2, 5 ); my %h;
for my $t ( 0, 1 ) { bump( $t ? $p : $q ); bump( $t ? $a[0] : $a[3] ); bump( $t ? $h{x} : $t ? $p : $h{y} ) } no warnings; say "$p $q @a ", join ',', map { "$_$h{$_}" } sort keys %h;
for my $x ( $p ? $a[6] : do { $q } ) { } say scalar @a; for my $x ( map { $_ } $p ? $a[9] : 0 ) { } say scalar @a; $_ = 7 for $q > 100 ? $p : $q; say "$p $q";
EOP
same q{096: a my its condition skipped keeps what it held} => <<'EOP';
no warnings;
sub d ($n) { my $v = 1 if $n; my $o = $v; $v = []; return $o }
say ref d(0); say ref \d(0), ref d(0); say d(1); say defined d(0) ? 'kept' : 'cleared';
EOP
same q{096: whatever the store, the loop or the way out} => <<'EOP';
no warnings;
sub cat ($n) { my $v = "a" if $n; $v .= "x"; return $v } say join ',', map { cat($_) } 0, 0, 1, 0, 0;
sub inc ($n) { $n and my $v = 10; $v++; return $v } say join ',', map { inc($_) } 0, 0, 1, 0, 0;
sub bare ($n) { my $v if $n; $v++; $v } say join ',', map { bare($_) } 0, 0, 1, 0, 0;
sub lp ($n) { my @r; for my $i (0 .. $n) { my $v = 5 if $i == 2; push @r, $v; $v = $i } return "@r" } say lp(3); say lp(1);
sub early ($n, $m) { my $v = 3 if $n; return "e$v" if $m; $v += 1; return $v } say join ',', early(0,0), early(1,1), early(0,0), early(0,1), early(0,0);
sub dies ($n) { my $v = 3 if $n; $v .= "d"; die "$v\n" if $n; return $v } say dies(0); try { dies(1) } catch ($e) { print $e } say dies(0);
sub never ($n) { my $v = 1 if $n; return $v } say never(1); say defined never(0) ? 'def' : 'undef';
EOP
same q{397, 404: an empty pattern is the last one that matched} => <<'EOP';
my $is = 'y' =~ /(x)|y/; my ($got) = 'y' =~ //; say defined $got ? "[$got]" : 'undef'; 'x' =~ /(x)|y/; my ($g) = 'x' =~ ''; say defined $g ? "[$g]" : 'undef';
say join '|', split //, 'abc';
sub t ($s) { return $s =~ /b/ && 'ab' =~ // ? 'yes' : 'no' } say t('b'), t('a');
EOP
same q{397: in a block, past a match that failed, with its own flags} => <<'EOP';
no warnings;
my $z = "xbx"; say "0 ", ( $z =~ // ? 'y' : 'n' );
if ( "xbx" =~ /(b)/ ) { say "2 ", ( "abc" =~ // ? 'y' : 'n' ), ( "zzz" =~ // ? 'y' : 'n' ); my ($c) = "aBb" =~ //; say $c }
{ "q" =~ /q/; say "3 ", ( "zq" =~ // ? 'y' : 'n' ) } say "3 ", ( "zzq" =~ // ? 'y' : 'n' );
"e" =~ /E/i; say "4 ", ( "w" =~ // ? 'y' : 'n' ), ( "eE" =~ // ? 'y' : 'n' ); "f" =~ /g/; say "6 ", ( "ke" =~ // ? 'y' : 'n' );
say "8 ", join '|', split //, "abc"; my $s = "k"; $s =~ /k/ and say "9 ", ( "ok" =~ // ? 'y' : 'n' ), ( "on" =~ // ? 'y' : 'n' );
EOP
same q{404: its groups, and none} => <<'EOP';
no warnings;
my $is = 'y' =~ /(x)|y/; my ($got) = 'y' =~ //; say defined $got ? "[$got]" : 'undef'; 'x' =~ /(x)|y/; my ($g) = 'x' =~ ''; say defined $g ? "[$g]" : 'undef';
"zz" =~ /(c)/; my @l = "zz" =~ //; say scalar @l; my $n = () = "abab" =~ /b/; say "10 ", ( "ab" =~ // ? 1 : 0 );
EOP
same q~329: a method on STDOUT or STDERR by name~ => <<'EOP';
my $n = 1; say eval { STDERR->autoflush(1); $n = 2; 1 } // $@; say $n; STDOUT->say("hi"); STDOUT->printf("%d-%s\n", 5, "x"); STDOUT->print("a", 1.5, "\n");
my @l = ( 3, 4 ); STDOUT->say(@l); STDERR->print("to err\n"); my $ok = STDOUT->print("v\n"); say $ok ? 'ok' : 'no'; STDOUT->autoflush; sub f { STDOUT->say(@_) } f( 7, 8 );
package P { sub g { STDOUT->say('in P') } } P::g(); package STDX { sub say { CORE::say 'mine' } } STDX->say;
my $v = "var"; my %h = ( k => "el" ); our $g = "pkg"; STDOUT->say( $v, $h{k}, $g ); STDOUT->print( $h{none} // "none", "\n" ); STDOUT->printf( "%s\n", $v ); say scalar keys %h;
EOP
same q~334: a sub with no body dies, and hides its parent's~ => <<'EOP';
package Top { sub m { return 1 } }
package Lazy { use parent -norequire, 'Top'; sub m; }
package main;
my $got = eval { Lazy->m }; say $got // "died: $@"; say Lazy->can('m') ? 'can' : 'no'; say defined &Lazy::m ? 'def' : 'undef';
EOP
same q~334: one called on an object, and as a sub~ => <<'EOP';
package Top { sub new { bless {}, shift } sub m { return 1 } sub n { return 'n' } }
package Lazy { our @ISA = ('Top'); sub m; sub n { return 'lazy n' } sub defd; sub defd { 'd' } }
package main;
my $o = Lazy->new; say $o->n, $o->defd;
sub try_it ($x) {
    my $r = eval { $x->m }; return $r // "died: $@";
}
print try_it($o); print try_it( Top->new ), "\n"; sub gone; eval { gone(1) }; print $@; say defined &gone ? 1 : 0;
EOP
same q{224: an argument beside the one that is made a hash} => <<'EOP';
sub g { $_[0][ $_[1] ] = $_[0][ $_[1] ] . '!' } sub f { my $l = [qw(a b)]; my $i = 0; for my $x (@$l) { g( $l, $i++ ) } return "@$l" } say f();
sub h { my $n = $_[1]{n}; $_[1]{seen}++; return $n } my ( $c, $v ) = ( 1, 5 ); my $u; h( $c ? $v : 0, $u ); say $u->{seen}, $v;
sub k { shift; $_[0]{z} = 1 } my ( $p, $q ); k( $p, $q ); say defined $p ? 'p' : '-', $q->{z};
EOP
same q{350: an element of an element, picked before a call that may move it} => <<'EOP';
sub k ( $o, $n ) { delete $o->{fn}{x}; return "k$n" }
sub by ( $o, $n ) { if ( my $g = $o->{fn} ) { return $g->{$n} //= k( $o, $n ) } return 'none' }
sub at ( $o, $n ) { if ( my $g = $o->{l} ) { return $g->[$n] //= k( $o, $n ) } return 'none' }
my $o = { fn => { x => 1 }, l => [] }; say by( $o, 1 ), by( $o, 1 ), at( $o, 1 ), at( $o, 1 ), by( {}, 1 ); say join ',', sort keys $o->{fn}->%*;
my %h; my $n = 0; sub make { $n++; delete $h{z}; return "v$n" } $h{a}{k} //= make(); $h{a}{k} //= make(); $h{b}[2] .= make(); say "$h{a}{k} $h{b}[2]";
EOP

# (perl dies there, "Modification of a read-only value"; T2 stops with its own message)
{
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh q{use v5.42; package P { sub name { return $_[0]{name} } } P::name(undef); say 'on';};
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    like( $r->{llvm}{err}, qr/read-only/, '224: undef handed over is no variable to make a hash of' );
    is( $r->{llvm}{out}, '', 'and the program stops there' );
}
done_testing;
