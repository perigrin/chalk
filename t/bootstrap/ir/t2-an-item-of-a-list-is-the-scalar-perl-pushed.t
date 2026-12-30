# ABOUTME: an item of a list -- a call's argument, one of [...], {...}, a join or a map -- is the scalar perl pushed:
# ABOUTME: a later item, or the callee, that stores it or moves it is seen through it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();


sub same ( $src, $name ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // '', "\n", $r->{llvm}{out} // '', "want\n", $r->{perl}{out} // '';
}

same( <<'EOP', q{a hash element beside a call that stores it} );
my %h = (a => 1, b => 2); my %f = (go => sub { $h{a} = 5; 7 }); my $f = $f{go}; my $r = [ $h{a}, $f->() ]; print "@$r\n";
EOP

same( <<'EOP', q{one that is not there: undef, and not made} );
my %h = (a => 1); my %f = (go => sub { $h{zz} = 5; 7 }); my $f = $f{go}; my $r = [ $h{zz}, $f->() ]; print defined $r->[0] ? "def" : "undef", " $r->[1]\n"; my $q = [ $h{yy}, $f->() ]; print join(',', sort keys %h), "\n";
EOP

same( <<'EOP', q{a hash constructor's item} );
my %h = (a => 1, b => 2); my %f = (go => sub { $h{a} = 5; 7 }); my $f = $f{go}; my $r = { k => $h{a}, v => $f->() }; print "$r->{k} $r->{v}\n";
EOP

same( <<'EOP', q{an array element a later item moves} );
my @a = (10, 20, 30); my %f = (go => sub { shift @a; 7 }); my $f = $f{go}; my $r = [ $a[1], $f->() ]; print "@$r @a\n";
EOP

same( <<'EOP', q{a call's argument, moved} );
my @a = (10, 20, 30); my %f = (go => sub { shift @a; 7 }); my $f = $f{go}; sub g { "<@_>" } print g($a[1], $f->()), " @a\n";
EOP

same( <<'EOP', q{a map's item its block moves} );
my @a = (10, 20, 30); my %f = (go => sub { shift @a; 7 }); my $f = $f{go}; print join(',', map { $f->(); $_ } $a[1], 7), " @a\n";
EOP

same( <<'EOP', q{X // Y as a call's argument} );
my %h = (a => 1); my $k = 3; my %f = (go => sub { $h{a} = 5; 7 }); my $f = $f{go}; sub g { "<@_>" } print g($h{a} // $k, $f->()), "\n"; print g($h{q} // $k, $f->()), "\n";
EOP

same( <<'EOP', q{a field in an arm that is a list} );
use feature 'class'; no warnings; class P { field $l :param = undef; field $f :param = 'F'; method bump { $f = 'G'; $l++; ('z') } method h { return join('|', 'P', ( defined $l ? ( 'site', $f, $l ) : () ), $self->bump()) } } print P->new(l => 3)->h, "\n", P->new->h, "\n";
EOP

same( <<'EOP', q{a sprintf beside a sub that stores none of its arguments} );
use v5.42; no strict; my %s = (q => 4); sub _c ($s) { $s =~ s/([^a-z])/sprintf('%02X', ord $1)/ge; $s } my @l; for my $s (sort keys %s) { push @l, sprintf('%s%d [%d] "%s"', '@s', $s{$s}, length($s) + 1, scalar _c("$s-")) } print "@l\n";
EOP

same( <<'EOP', q{an element of an element} );
my %h = (a => { n => 1 }, b => 2); my $keep = $h{a}; my %f = (go => sub { $h{a} = { n => 6 }; 7 }); my $f = $f{go}; my $r = [ $h{a}{n}, $f->() ]; print "@$r\n";
EOP

same( <<'EOP', q{in a loop} );
my @a = (1, 2, 3); my @o; my %f = (go => sub { $_++ for @a; 7 }); my $f = $f{go}; for my $i (0 .. 3) { push @o, [ $a[$i], $f->() ] } print join('|', map { defined $_->[0] ? $_->[0] : 'u' } @o), " @a\n";
EOP

same( <<'EOP', q{a method's argument} );
package O { sub new { bless {n => 0}, shift } sub m { my ($s, $x, $y) = @_; "<$x $y>" } } my %h = (a => 1); my $o = O->new; my %f = (go => sub { $h{a} .= "b"; 7 }); my $f = $f{go}; print $o->m($h{a}, $f->()), "\n";
EOP

same( <<'EOP', q{a join's, in an arm that is a list} );
my @a = (3, 4); my %f = (go => sub { $a[0] = 'z'; 7 }); my $f = $f{go}; my $s = join('-', 'p', ($a[1] ? ('q', $a[0]) : ()), $f->()); print "$s\n"; my $e = join('-', 'p', ($a[9] ? ('q', $a[0]) : ()), $f->()); print "$e\n";
EOP

same( <<'EOP', q{an argument that is not there, stored by the callee} );
my %h = (a => 1); sub g { $_[0] = 5; $_[1] } my %f = (go => sub { $h{b} = 2; 7 }); my $f = $f{go}; g($h{zz}, scalar $f->()); print join(',', map { "$_=$h{$_}" } sort keys %h), "\n";
EOP

same( <<'EOP', q{one that is not there, made by a later argument} );
my %h = (a => 1); sub g { "@_" } my %f = (go => sub { $h{zz} = 2; 7 }); my $f = $f{go}; { no warnings; print g($h{zz}, scalar $f->()), "\n"; }
EOP

same( <<'EOP', q{a map's and a grep's, stored by the block} );
my %h = (a => 1, b => 2); my %f = (go => sub { $h{a} = 6; 7 }); my $f = $f{go}; my @r = map { $f->(); $_ * 2 } $h{a}, $h{b}; print "@r\n"; my @g = grep { $f->(); $_ > 2 } $h{a}, $h{b}; print "@g\n";
EOP

same( <<'EOP', q{stored by a local and by a list assignment} );
my %h = (a => 1); my %f = (go => sub { local $h{a} = 5; 7 }); my $f = $f{go}; my $l = [ $h{a}, $f->() ]; print "@$l\n"; my %g = (go => sub { ($h{a}, $h{b}) = (3, 4); 7 }); my $g = $g{go}; my $m = [ $h{a}, $g->() ]; print "@$m\n";
EOP

same( <<'EOP', q{X // Y of two variables} );
my ($x, $y) = (1, undef); my %f = (go => sub { $x = 5; $y = 6; 7 }); my $f = $f{go}; sub g { join ':', map { $_ // 'u' } @_ } print g($y // $x, scalar $f->()), "\n";
EOP

same( <<'EOP', q{X || Y of two variables} );
my ($x, $y) = (1, undef); my %f = (go => sub { $x = 5; $y = 6; 7 }); my $f = $f{go}; sub g { join ':', map { $_ // 'u' } @_ } print g($x || $y, scalar $f->()), "\n";
EOP

same( <<'EOP', q{X // a constant} );
my ($x, $y) = (1, undef); my %f = (go => sub { $x = 5; $y = 6; 7 }); my $f = $f{go}; my $l = [ $x // 1, $f->() ]; print "@$l\n";
EOP

same( <<'EOP', q{X // an element read through a reference} );
my $o = { r => undef, f => { r => 3 } }; my %f = (go => sub { $o->{f}{r} = 8; 7 }); my $f = $f{go}; sub g { "@_" } print g($o->{r} // $o->{f}{r}, $f->()), "\n";
EOP

same( <<'EOP', q{$_ over a grep} );
my %f = (go => sub { 7 }); my $f = $f{go}; my %h = (b => 1, a => 2); my %s = (a => 1, b => 1); my @p; push @p, [ $_, $f->() ] for grep { $s{$_} } sort keys %h; print join(',', map { "@$_" } @p), "\n";
EOP

same( <<'EOP', q{$_ over an array} );
my %f = (go => sub { 7 }); my $f = $f{go}; my @a = (3, 4); my @p; push @p, [ $_, $f->() ] for @a; print join(',', map { "@$_" } @p), "\n";
EOP

same( <<'EOP', q{X // Y inside a condition} );
my $b = { fn => { ret => 3 } }; my %f = (go => sub { $b->{fn}{ret} = 9; 7 }); my $f = $f{go}; sub w { "@_" } my $c = 1; if ( $c and my $why = w( $b->{root} // $b->{fn}{ret}, $f->() ) ) { print "$why\n" }
EOP

same( <<'EOP', q{$_ beside a method call} );
package O { sub new { bless {n => 0}, shift } sub func { my ($s, $x) = @_; $s->{n}++; $s->{cb}->($x) if $s->{cb}; return { name => "f$x" } } } my $b = O->new; my %sub = (b => 1, a => 2); my @fns; push @fns, [ $_, $b->func( $sub{$_} )->{name} ] for grep { $sub{$_} } sort keys %sub; print join(',', map { "@$_" } @fns), "\n";
EOP

# A TEXT THAT THE PROGRAM MADE ("$x") IS ITS OWN: no conversion that B::SoN wrote goes because its value has the type.
same( <<'EOP', q{"$x" as an argument, beside a later one that stores $x} );
my $x = 1; sub P::m { shift; join ",", @_ } sub c { $x = 9; "c" } print P->m( "$x", c() ), "\n";
EOP

same( <<'EOP', q{... that the callee stores} );
my $x = 1; my $s = "a"; sub P::g { shift; $x = 9; $s = "z"; join ",", @_ } print P->g( "$x", "$s", $x, $s ), "\n";
EOP

same( <<'EOP', q{... that the callee writes through $_[0]} );
my $t = "b"; my $n = 7; sub ch { $_[0] .= "!"; return } ch("$t"); ch("$n"); print "$t $n\n";
EOP

same( <<'EOP', q{... an item of a for and of a map that write it} );
my $t = "b"; my $n = 7; for my $e ( "$t", "$n" ) { $e .= "?" } print "$t $n\n"; my @l = map { $_ .= "m"; $_ } "$t", "$n"; print "@l $t $n\n";
EOP

# (... and the last item of a sub's list is a value in its caller's context, not the list of a call)
same( <<'EOP', q{a sub that ends in a list of calls, in scalar context} );
sub e0 { () } sub x2 { (4, 5) } sub c1 { my $x = shift; return "t" if $x; (e0(), e0()) } sub c2 { my $x = shift; return "t" if $x; (x2(), x2()) } my $s = c1(0); print defined $s ? "d:$s" : "u", c1(0) ? "T" : "F"; $s = c2(0); print " $s\n";
EOP

done_testing;
