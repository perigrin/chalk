# ABOUTME: Audit 8's LOUD valid programs of f8-b's area: a map over a copy of @_ made after a store (its
# ABOUTME: elements scalars), and a value perl makes new or an array in a do handed to an alias. == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Each died in chalk where perl printed: `my @c = @_` after a store typed
# @c's elements as arrays ("an array element read through no ARRAY
# reference"); a folded constant, a post-increment's or a list assignment's
# count, a counting tr///, or `do { @a }` handed to an alias died "read-only".
# The rest guard what that fix must not touch: a literal or `use constant`
# stays read-only, a substr assignment only read stays perl's, a folded
# `-norequire` in a `use` is no effect, `push @l, $x, (LIST = LIST)` loads.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

# trb804 (`$_ .= "!" for (substr($x, 0, 1) = "z")`): perl's alias is the
# substr's magic lvalue, which the wire has no place for: refused by name.
my %REFUSED = ( trb804 => qr/substr or \$#a as a foreach/ );
while ( my $line = <DATA> ) {
    chomp $line;
    my ( $name, $src ) = split /\t/, $line, 2;
    next unless defined $src;
    my ( $v, $why ) = verdict($src)->@*;
    if ( my $re = $REFUSED{$name} ) { ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ $re, "perl's answer or refused by name: $name" ) or diag "$v $why"; next }
    is( $v, 'SAME', "perl's answer: $name" ) or diag "$why\n$src";
}

done_testing;

__DATA__
trf003	my $x = 1; my $g = sub { undef $x; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf017	my $x = 1; my $g = sub { undef($x); my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf031	my $x = 1; my $g = sub { $x = undef; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf045	my $x = 1; my $g = sub { $x = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf059	my $x = 1; my $g = sub { $x++; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf073	my $x = 1; my $g = sub { $x .= "a"; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf227	my $x = 1; my $g = sub { $x x= 3; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf241	my $x = 1; my $g = sub { $x **= 2; $x <<= 1; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf269	my $x = 1; my $rx = \$x; my $g = sub { $$rx = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf367	my $x = 1; sub st { $x = 9 } my $g = sub { st(); my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf381	my $x = 1; sub st { undef $x } my $g = sub { st(); my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf451	our $x = 1; my $g = sub { $main::x = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf465	our $x = 1; my $g = sub { ${"x"} = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf493	my @x = (1, 2); my $g = sub { $x[0] = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x[0]), "\n";
trf507	my @x = (1, 2); my $g = sub { @x[0, 1] = (8, 9); my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x[0]), "\n";
trf521	my @x = (1, 2); my $g = sub { $_++ for @x; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x[0]), "\n";
trf535	my @x = (1, 2); my $g = sub { $x[1] = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x[-1]), "\n";
trf563	my @x = (1, 2); my $g = sub { $x[1] = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->(@x), "\n";
trf591	my @x = (1, 2); my $g = sub { push @x, 3; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->(@x), "\n";
trf603	my @x = (1, 2); my $g = sub { unshift @x, 0; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->(@x), "\n";
trf629	my %x = (k => 1); my $g = sub { $x{k} = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x{k}), "\n";
trf643	my %x = (k => 1); my $g = sub { $x{j} = 5; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x{k}), "\n";
trf657	my %x = (k => 1); my $g = sub { $_++ for values %x; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x{k}), "\n";
trf713	my $x = [1, 2]; my $g = sub { $x->[0] = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x->[0]), "\n";
trf727	my $x = [1, 2]; my $g = sub { $x->[0] = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->(@$x), "\n";
trf741	my $x = [1, 2]; my $g = sub { undef $x; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf754	my $x = {k => 1}; my $g = sub { $x->{k} = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x->{k}), "\n";
trf782	my $x = {k => [1]}; my $g = sub { $x->{k}[0] = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x->{k}[0]), "\n";
trf796	my $x = {k => [1]}; my $g = sub { $x->{k}[0] = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->(@{$x->{k}}), "\n";
trf810	my $x = 1; my $g = sub { { local $_ = 5; $x = $_ }; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf822	my $x = 1; my $g = sub { eval { $x = 9; die "d\n" }; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf836	my $x = 1; my $g = sub { if ($x) { undef $x }; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf850	my $x = 1; my $g = sub { undef $x for 1; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf864	my $x = 1; my $g = sub { my $i = 0; while ($i++ < 1) { undef $x }; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf878	my $x = 1; my $g = sub { $x = $x + 1 for 1 .. 3; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trf892	my $x = 1; my $g = sub { undef $x if @_ > 0; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
trb110	my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } $_ .= "!" for ($x++); print "|$x $y @a $h{k}\n";
trb111	my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub set { $_[0] = "S" } set(($x++)); print "|$x $y @a $h{k}\n";
trb112	my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub setl { $_[-1] = "S" } setl(($x++)); print "|$x $y @a $h{k}\n";
trb706	my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub set { $_[0] = "S" } set((scalar(($x, $y) = (7, 8, 9)))); print "|$x $y @a $h{k}\n";
trb707	my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } sub setl { $_[-1] = "S" } setl((scalar(($x, $y) = (7, 8, 9)))); print "|$x $y @a $h{k}\n";
trb804	my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } $_ .= "!" for (substr($x, 0, 1) = "z"); print "|$x $y @a $h{k}\n";
trk0428	my $x = 1; my $y = 2; my @a = (1, 2, 3); my %h = (a => 1, b => 2); my $r = [1, 2]; my $s = \$x; our $g = 4; our @ga = (5, 6); my $c = 1; my $o = {f => 1, l => [1, 2]}; sub rx { $x } sub lv :lvalue { $x } sub set { return unless @_; $_[0] = 9 } set(do { @a }); print join(",", $x, $y, "@a", (map { "$_=$h{$_}" } sort keys %h), "@$r", $g, "@ga", $o->{f}, "@{$o->{l}}"), "\n";
trk0429	my $x = 1; my $y = 2; my @a = (1, 2, 3); my %h = (a => 1, b => 2); my $r = [1, 2]; my $s = \$x; our $g = 4; our @ga = (5, 6); my $c = 1; my $o = {f => 1, l => [1, 2]}; sub rx { $x } sub lv :lvalue { $x } sub last_ { return unless @_; $_[-1] = 7 } last_(do { @a }); print join(",", $x, $y, "@a", (map { "$_=$h{$_}" } sort keys %h), "@$r", $g, "@ga", $o->{f}, "@{$o->{l}}"), "\n";
trk0431	my $x = 1; my $y = 2; my @a = (1, 2, 3); my %h = (a => 1, b => 2); my $r = [1, 2]; my $s = \$x; our $g = 4; our @ga = (5, 6); my $c = 1; my $o = {f => 1, l => [1, 2]}; sub rx { $x } sub lv :lvalue { $x } sub { return unless @_; $_[0]++ }->(do { @a }); print join(",", $x, $y, "@a", (map { "$_=$h{$_}" } sort keys %h), "@$r", $g, "@ga", $o->{f}, "@{$o->{l}}"), "\n";
trm30	my @r = map { $_->[0] } sort { $a->[1] <=> $b->[1] or $a->[0] cmp $b->[0] } map { [$_, tr/a//] } qw(banana apple cat aa); print "@r\n";
trs024	sub set { $_[0]++ } set(1 + 1); print "alive\n";
literal	sub set { $_[0]++ } set(2); print "alive\n";
bare-undef	sub set { $_[0]++ } set(undef); print "alive\n";
map-folded	my @r = map { $_ .= "!" } (1 + 1, 3 * 2); print "@r\n";
do-array-alias	my @a = (1, 2, 3); sub set { $_[0] = 9 } set(do { @a }, 4); print "@a\n";
tr-count-stacked	my $s = "aab"; my $n = ($s =~ tr/a//); print "$n $s\n";
trs037	use constant K => 5; for (K) { $_++ } print "alive\n";
const-sub-arg	use constant K => 5; sub set { $_[0]++ } set(K); print "alive\n";
use-parent-norequire	package S; sub n { "s" } package C; use parent -norequire, "S"; package main; print C->n, "\n";
trb346	my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my @l; push @l, $x, (($a[0], $a[1]) = ($a[1], $a[0])); print "@l|$x $y @a\n";
trb803	my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } for my $e ($x, (substr($x, 0, 1) = "z")) { print "$e," } print "|$x $y @a\n";
trb807	my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my @m = map { $_ . "m" } (substr($x, 0, 1) = "z"); print "@m|$x $y @a\n";
tl05	package Shape; sub new { my ($c, %a) = @_; my $s = bless {%a}, $c; $s->init; $s } sub init { } sub area { 0 } sub describe { my $s = shift; ref($s) . ":" . $s->area } package Circle; use parent -norequire, "Shape"; sub init { $_[0]{r} //= 1 } sub area { int(3.14159 * $_[0]{r} ** 2) } package Rect; use parent -norequire, "Shape"; sub area { $_[0]{w} * $_[0]{h} } package Square; use parent -norequire, "Rect"; sub init { $_[0]{h} = $_[0]{w} } package main; print join(" ", map { $_->describe } Circle->new(r => 2), Rect->new(w => 2, h => 3), Square->new(w => 4), Circle->new, Shape->new), "\n";
