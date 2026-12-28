# ABOUTME: A foreach over a list a map or a grep built and a `my` names holds its element, as perl's alias does,
# ABOUTME: though the body shifts, pops or splices the list under it.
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
    print $fh "use v5.42; no warnings; our \$n = 0 + ( \$ENV{T2_N} // 120 );\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}\nperl: $r->{perl}{out}";
}

my $B = 'my @b = map { "e$_" } 1 .. 4; ';
same 'shift'            => $B . 'for my $e (@b) { shift @b if $e eq "e1"; print "$e\n" }';
same 'shift, in a block' => $B . 'for my $e (@b) { if ( $e eq "e1" ) { shift @b } print "$e\n" }';
same 'unshift'          => $B . 'my $k = 0; for my $e (@b) { unshift @b, "z" if !$k++; print "$e\n"; last if $k > 6 }';
same 'splice'           => $B . 'for my $e (@b) { splice @b, 0, 1 if $e eq "e2"; print "$e\n" }';
same 'of a grep'        => 'my @b = grep { $_ ne "x" } map { "e$_" } 1 .. 4; for my $e (@b) { shift @b if $e eq "e1"; print "$e\n" }';
same 'untouched'        => $B . 'for my $e (@b) { $e .= "!"; print "$e\n" } print "@b\n"; print "$_\n" for grep { $_ ne "e2!" } @b;';
done_testing;
