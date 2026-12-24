# ABOUTME: `f( $c ? $h->{a}{b} : () )`: the arm taken makes $h->{a}, as perl's does, and hands on the element's own
# ABOUTME: place.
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

same( <<'EOP', q{made only where the arm is taken} );
use v5.42; sub g (@a) { scalar(@a) . ( $a[1] // "u" ) } sub f ($n, $o) { return g(1, ($o eq "C" ? $n->{f}{p} : ())) } my %h = (f => { p => 5 }); my %e; print f(\%h, "C"), f(\%h, "D"), f(\%e, "D"), exists $e{f} ? "v" : "-", f(\%e, "C"), exists $e{f} ? "v" : "-", exists $e{f}{p} ? "v" : "-", "\n";
EOP

same( <<'EOP', q{stored through by the callee} );
use v5.42; sub g { $_[1] = 9 if @_ > 1; scalar @_ } sub f ($n, $o) { return g(1, ($o eq "C" ? $n->{f}{p} : ())) } my %h = (f => { p => 5 }); my %e; print f(\%h, "D"), $h{f}{p}, f(\%h, "C"), $h{f}{p}, f(\%e, "C"), $e{f}{p}, "\n";
EOP

same( <<'EOP', q{with nothing to make} );
use v5.42; sub g { $_[1] = 9 if @_ > 1; scalar @_ } sub f ($n, $o) { return g(1, ($o eq "C" ? $n->{p} : ())) } my %h = (p => 5); my %e; print f(\%h, "D"), $h{p}, f(\%h, "C"), $h{p}, f(\%e, "C"), $e{p}, "\n";
EOP

same( <<'EOP', q{a method's argument} );
use v5.42; package O { sub new { bless {}, shift } sub set ($s, $x, $y = "none") { $s->{v} = "$x$y"; $s } } sub f ($o, $n, $op) { $o->set($n->{f}{l}, ($op eq "C" ? $n->{f}{p} : ())) if $op ne "X" && defined $n->{f} && defined $n->{f}{l}; $o->{v} // "-" } print f(O->new, { f => { l => 1, p => 2 } }, "C"), f(O->new, { f => { l => 1 } }, "D"), f(O->new, {}, "C"), "\n";
EOP

same( <<'EOP', q{an element in each arm} );
use v5.42; sub g { $_[0] = 9; $_[0] } sub f ($n, $c) { return g($c ? $n->{f}{p} : $n->{q}) } my %h = (f => { p => 5 }, q => 6); print f(\%h, 1), $h{f}{p}, $h{q}, f(\%h, 0), $h{q}, "\n"; my %e; f(\%e, 0); print join(",", sort keys %e), "\n";
EOP

done_testing;
