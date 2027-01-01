# ABOUTME: After a foreach, a map or a grep, $1 is again the text of the match from before it.
# ABOUTME: B::SoN left the match of the loop's body standing, so T2 printed that one's text.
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

same q{a foreach} => <<'EOP';
my $s = 'abc'; $s =~ /(a)/; for my $i ( 1, 2 ) { $s =~ /(b)/ } print "$1\n"; $s =~ /(c)/ for 1; print "$1\n";
EOP
same q{one that a match ends early} => <<'EOP';
my $s = 'abc'; $s =~ /(a)/; for ( 1, 2 ) { next if $s =~ /(c)/; print 'no' } print "$1\n"; for (1) { last if $s =~ /(c)/ } print "$1\n";
EOP
same q{a map and a grep} => <<'EOP';
my $s = 'abc'; $s =~ /(a)/; my @l = ( $1, ( map { $s =~ /(b)/; $1 } 1, 2 ), $1 ); print "@l\n";
my ($f) = grep { $s =~ /(b)/ && $1 eq 'b' } 1; print "$f $1\n";
EOP
same q{one in another} => <<'EOP';
my $s = 'abc'; $s =~ /(a)/; my @l = map { my @m = map { $s =~ /(c)/; $1 } 1; $s =~ /(b)/; ( @m, $1 ) } 1; print "@l $1\n";
EOP

done_testing;
