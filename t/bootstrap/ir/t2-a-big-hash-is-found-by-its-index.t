# ABOUTME: A hash of more than eight pairs is looked up by its index (T2): right after a delete, a clear, a copy and a
# ABOUTME: local, and quick -- 40,000 keys stored and read in the time a walk of the pairs would take for a tenth of it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

for my $case (
    [ 'a delete, a clear, a whole assign', <<'P' ],
my %h; $h{"k$_"} = $_ for 1 .. 40; my @o; delete $h{k3}; $h{k3} = 7; push @o, $h{k40}, $h{k3}, scalar( keys %h ), exists $h{k99} ? 1 : 0; delete $h{"k$_"} for 5 .. 30; push @o, exists $h{k12} ? 1 : 0, $h{k31}, $h{k4}; $h{k12} = 12; push @o, $h{k12}, $h{k40}; %h = (); push @o, exists $h{k40} ? 1 : 0; $h{"m$_"} = $_ for 1 .. 40; push @o, $h{m1}, $h{m40}, exists $h{k40} ? 1 : 0; %h = map { ( "p$_" => $_ ) } 1 .. 40; push @o, $h{p40}, exists $h{m1} ? 1 : 0; print "@o\n";
P
    [ 'number keys, keys past 0xFF, a copy, a local', <<'P' ],
my %h = map { ( $_ => 1 ) } 1 .. 30; $h{ $_ % 7 }++ for 1 .. 50; $h{"\x{2014}$_"} = $_ for 1 .. 20; my %g = %h; delete $g{5}; $g{x} = 1; print join( ",", map { $h{$_} // "u" } 0 .. 8, "\x{2014}3", "x" ), scalar( keys %h ), scalar( keys %g ), exists $g{5} ? 1 : 0, "\n"; { local $h{7}; local $h{new} = 5; print exists $h{7} ? 1 : 0, $h{new}, $h{30} } print $h{7}, exists $h{new} ? 1 : 0, "\n"; my @d; push @d, delete $h{$_} for 1 .. 20; print scalar(@d), $h{21}, exists $h{20} ? 1 : 0, "\n";
P
    [ '40,000 keys', <<'P' ],
sub f ($n) { my %h; for my $i ( 1 .. $n ) { $h{"k$i"} = $i } my $t = 0; for my $i ( 1 .. $n ) { $t += $h{"k$i"} } return $t } print f(40000), "\n";
P
) {
    my ( $name, $src ) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src"; close $fh;
    my $from = time;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
    # (a walk takes 20 s here, the index 1)
    cmp_ok time - $from, '<', 10, "$name: quick" if $name =~ /keys\z/;
}

done_testing;
