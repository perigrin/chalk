# ABOUTME: A loop over a slice walks the array's or hash's own elements: a deref in the body makes one an array,
# ABOUTME: and a foreach over it makes the elements it lacks.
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

same( <<'EOP', q{a deref of the topic handed to a call} );
my %h = (a => [1, 2], b => [3]); sub g { $_[0] * 10 } my @r = map { scalar(g(@$_)) } @h{qw(a b)}; my @k = sort keys %h; g(1); print "@r @k\n";
EOP

same( <<'EOP', q{a hash slice only read} );
my %h = (a => 1); for (@h{qw(a z)}) { my $q = $_ } print join(",", sort keys %h), "\n";
EOP

same( <<'EOP', q{an array slice past its end} );
my @a = (1); for (@a[0, 3]) { my $q = $_ } print scalar(@a), "\n";
EOP

same( <<'EOP', q{an array beside another item, stored by name} );
my @a = (7, 8); for my $e (3, @a) { $a[1] = 5; push @a, 6 if @a < 3; print $e // "u", "\n" }
EOP

done_testing;
