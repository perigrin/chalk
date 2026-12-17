# ABOUTME: `( my $b = $c ) =~ s/(..)/expr/ge` substitutes into the `my` the copy made,
# ABOUTME: as perl does -- not refused as a subject that is no plain variable.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (t2-runtime-strings-are-sized.t: `( my $bytes = $c ) =~
# s/\\([0-9A-Fa-f]{2})/chr hex $1/ge`).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{my $c = "a1b2"; ( my $q = $c ) =~ s/(\d)/$1*3/ge; print "$c $q\n";}, 'a `my` copy substituted with /e' ],
    [ q{my $c = 'x\41y\42'; ( my $b = $c ) =~ s/\\\\([0-9A-Fa-f]{2})/chr hex $1/ge; print "$b\n";}, 'the test\'s own shape: hex escapes' ],
    [ q{my @r; for my $c ("a1", "b22") { ( my $q = $c ) =~ s/(\d)/$1+1/ge; push @r, $q } print "@r\n";}, 'in a loop: a fresh copy each pass' ],
    [ q{sub k { $_[0] } my $c = "a1"; ( my $q = $c ) =~ s/(\d)/$1*3/ge; print k($q), " $c\n";}, 'the copy handed to a sub (a `my` in memory)' ],
    [ q{sub k { $_[0] } for my $c ("a1", "b2") { ( my $q = $c ) =~ s/(\d)/$1*3/ge; print k($q), "\n" }}, 'the same in a loop' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
