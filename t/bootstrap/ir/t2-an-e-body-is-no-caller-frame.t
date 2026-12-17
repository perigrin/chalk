# ABOUTME: In a program that reads caller, an s///e body is called with no frame of
# ABOUTME: its own -- perl's caller in it sees the sub around the s///, as chalk's does.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (t2-runtime-strings-are-sized.t: Test::Chalk reads caller,
# and the file runs `s/\\(..)/chr hex $1/ge`).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{sub w { my ( undef, undef, $l ) = caller(0); $l } my $c = "a1"; ( my $q = $c ) =~ s/(\d)/$1*3/ge; print w(), " $q\n";}, 'caller read elsewhere; an e-body that calls nothing' ],
    [ q{sub w { my ( undef, undef, $l ) = caller(0); $l } sub f { my $s = "a1b2"; $s =~ s/(\d)/chr(64 + $1)/ge; w() . " $s" } print f(), "\n";}, 'in a sub caller reads: its frame stays its own after the s///' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
