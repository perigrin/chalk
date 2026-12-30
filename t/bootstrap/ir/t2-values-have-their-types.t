# ABOUTME: Programs whose types were once too narrow, or that T2 read by a type in place of the value: each is lowered
# ABOUTME: with the check of every value against its type, and its answer is perl's.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::TapDiff;

BEGIN { $ENV{CHALK_T2_CHECK_TYPES} = 1 }

sub same ( $name, $source ) {
    my ( $fh, $path ) = Chalk::Test::Temp->file('.pl');
    print {$fh} $source;
    close $fh or die "$path: $!";
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($path);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\n$r->{llvm}{err}";
    return;
}

same( 'a write through a substr that is an alias', <<'P' );
use v5.42; my $x = 1; $_++ for substr($x, 0, 1); print "$x\n";
P
same( 'a reference to one arm of a choice', <<'P' );
use v5.42; sub g { my ($c) = @_; my $v = 7; my $r = \($c ? $v : 0); $$r = 9 if $c; return "$v" } print g(1), g(0), "\n";
P
same( '... to each item of one', <<'P' );
sub g { my ($c) = @_;
my $s = 5;
my $t = 6;
my @r = \($c ? ($s, $t) : ());
${$r[1]} = 0 if $c;
return scalar(@r) . " $s $t" } print g(1), "|", g(0), "\n";
P
same( 'an element that a foreach makes', <<'P' );
our @a = (1); for ($a[0], $a[2]) { $_ //= 7 } print scalar(@a), $a[2], "\n";
P
same( 'an element that may not be there, handed to a sub', <<'P' );
use v5.42; my $n = { body => 3 }; my $f = sub { $_[0] .= "y"; 1 }; for my $e (1, $n->{body} // ()) { my $x = $e; $f->($e) if $e > 1; print "$x$e," } print "$n->{body}\n";
P
same( 'a count through undef', <<'P' );
sub f { my ($s) = @_; my $g = scalar @{ $s->{s} }; $s->{t} = 1; "x$g" } print f({}), "\n";
P
same( '... and through more of them', <<'P' );
my $s = {}; my $n = @{ $s->{s} }; print defined $n ? "d$n" : "u", "\n"; my $u; my $k = @$u; print defined $k ? "d$k" : "u", "\n"; my $m = scalar(@{ $s->{q} }) + 1; print "$m\n"
P
same( '% of an element', <<'P' );
use v5.42; my $c = @ARGV + 7; my %h = (a => 7); my $m = $h{a} % 3; print "$m\n"; my @l = map { $_ % 2 } 1 .. 3; print "@l\n"; my %k; $k{$_} = $_ for 1 .. 4; my $s = 0; $s += $k{$_} % 3 for keys %k; print "$s\n";
P
same( 'a minus before text', <<'P' );
my $e = -"abc"; print $e, "\n"; { use integer; my $x = "abc"; my $e = -$x; print $e, "\n"; }
P
same( '$!', <<'P' );
$! = 2; print "$!\n"; $! = 0; print "[$!]\n";
P
same( 'an element read by name in its own loop', <<'P' );
my @a = (1, 2, 3); for (@a) { $_ .= "x" if $_ > 1; print $a[1] } print "\n";
P
same( '$_ written by a sub, of a sorted choice', <<'P' );
my @l = (3, 1, 2); sub p { $_ .= "w"; $l[2] = 9; return } p() for sort @l; print "@l\n"; p() for sort +( $l[0] ? \@l : [] )->@*; print "@l\n";
P
same( 'utf8::encode', <<'P' );
use v5.42; my $s = "a\x{e9}"; utf8::encode($s); print length($s), "\n"; my $n = 12; utf8::encode($n); print "$n\n"; my @a = (5); utf8::encode($a[0]); print "$a[0]\n";
P
same( '__SUB__', <<'P' );
use v5.42; sub f ($n) { return $n < 1 ? "end" : __SUB__->($n - 1) . $n } print f(3), "\n"; my $g = sub ($n) { return $n < 1 ? 0 : $n + __SUB__->($n - 1) }; print $g->(4), "\n";
P
same( '__SUB__ in a map', <<'P' );
use v5.42;
sub flat ($x) { my $f = sub ($y) { return map { ref $_ ? __SUB__->($_) : $_ } @$y };
my @l = $f->($x);
return "@l" } print flat( [ 1, [ 2, [ 3 ] ], 4 ] ), "\n";
P
same( 'a match of undef', <<'P' );
sub f { my ($v) = @_; return ($v =~ /x/ ? "x" : "-") . (defined(g($v)) ? "d" : "u") } sub g { return $_[0] } print f(undef), "\n";
P
same( '... in a sub that also has a capture', <<'P' );
sub f { my ($v) = @_; return ($v =~ /x/ ? "x" : "-") } print f(undef), "\n";
P
same( 'undef given on', <<'P' );
sub f { my ($v) = @_; return g($v) } sub g { return $_[0] } print defined f(undef) ? "d" : "u", "\n";
P
same( 'cells of closures in a closure', <<'P' );
sub w { my ($c, $b) = @_;
while ($c->()) { $b->() } } my %s = (n => 0);
w(sub { $s{n} < 3 }, sub { my $v = $s{n}++;
my $d = $v * 2;
my $f = sub { $s{"k$v"} = $d;
$d++ };
$f->();
$f->();
$s{l} .= $d });
print join(",", map { "$_$s{$_}" } sort keys %s), "\n";
P
same( '$_ written by a sub', <<'P' );
use v5.42; sub bump { $_ .= "!" } my @a = (1, 2); my $c = 0; for (@a) { bump(); $c++ if $a[0] eq "1!"; } print "$c @a\n";
P
same( 'a grep over a choice of a list and an element', <<'P' );
use v5.36;
my %cons;
my $in = [ 2, [3, undef] ];
for my $i (0 .. $#$in) { push $cons{$_}->@*, $i for grep { defined } ref $in->[$i] ? $in->[$i]->@* : $in->[$i] } say join(",", map { "$_=@{$cons{$_}}" } sort keys %cons);
P
same( '$self in a closure', <<'P' );
use v5.42; use experimental "class"; no warnings; class T { field $name :param :reader; method below ($of) { return $of->name . $name } method up ($o) { my $f = sub { return $self->name . $o->below($self) }; return $f->() . $o->below($self) } } print T->new(name => 3)->up( T->new(name => 4) ), "\n";
P
same( 'a variable that a block in a pattern writes', <<'P' );
my $n = 1; "ab" =~ /a(?{ $n .= "2" })/; print "$n\n";
P
same( 'a large integer or a fraction', <<'P' );
use v5.42;
my $c = @ARGV + 1;
my $x = $c ? 9007199254740993 : 0.5;
print $x, "\n";
my $i = 0;
while ($i < 5) { $i = $i + 1 } print $i, "\n";
my $j = 9223372036854775806;
my $k = 0;
while ($k < 3) { $j = $j + 1;
$k = $k + 1;
print $j, "\n" }
P
same( '~ of text that is a number', <<'P' );
use v5.42;
my $p = $ENV{NOPE} // "12"; my $q = ~$p; print "$q\n"; my $r = ~"12"; print "$r\n"; my $n = 12; print ~$n, "\n"; print ~$p eq ~"12" ? "same\n" : "other\n"; 
"12" =~ /([0-9]+)/; print ~$1, "\n"; my ($c) = "12" =~ /([0-9]+)/; print ~$c, "\n"; print ~$c eq ~"12" ? "same\n" : "other\n";
P
same( 'integers and fractions compared', <<'P' );
use v5.42;
my $i = $ENV{CHALK_NO_SUCH} // 9223372036854775807;
my $u = $i + 1;
my @v = ($i, $u, $i + $i + 1, 9007199254740993);
for my $x (@v) { for my $y (@v) { print "$x $y ", ($x <=> $y), ($x == $y ? "e" : "n"), "\n" } }
P
same( '% of what is infinite', <<'P' );
my $x = 2; $x = $x * $x for 1 .. 11; print $x % 3, " ", -$x % 3, "\n"; my $y = 3; $y = $y * $y for 1 .. 6; print $y % 7, "\n"; my @r = map { $_ % 3 } -4 .. 4; print "@r\n"; my $z = $x % 5; print $z + 1, "\n";
P
same( '% of a count', <<'P' );
use v5.42; my %h = map { ( $_ => 1 ) } 1 .. 3; my @d; push @d, $_ % 2 for 1 .. 5; $h{ $_ % 7 }++ for 1 .. 5; print "@d $h{1}\n";
P
same( 'a variable that nothing is stored in', <<'P' );
my $r = \my $x; print defined $$r ? "d" : "u", defined $x ? "d" : "u", "\n";
P
same( '... of a list', <<'P' );
my @r = \my ($x, @y); print scalar(@r), defined ${$r[0]} ? "d" : "u", "\n";
P
same( 'a choice of a list and a call, dropped', <<'P' );
use v5.42; use feature 'class'; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } sub mk ($n) { return G->new($n) } sub show ($o, @r) { print "s$o->{n} "; return 1 } 
for my $i (0, 1) { $i && show(G->new(1)); print 'x ' } print 'b ';
P
same( 'a counted object from one arm', <<'P' );
use v5.42; use feature 'class'; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } sub mk ($n) { return G->new($n) } sub show ($o, @r) { print "s$o->{n} "; return 1 } 
for my $i (0, 1) { my $r = $i ? show(G->new(1)) : 0; print "r$r " } print 'b ';
P

done_testing;
