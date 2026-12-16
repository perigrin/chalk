# ABOUTME: $< is a package scalar in main whose metaobject is Chalk::Impl::REAL_USER_ID (the MOP plan,
# ABOUTME: docs/plans/2026-12-16): read, it is getuid; stored, setreuid sets it (perl ignores a failure: $! says).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{print $< >= 0 ? "y\n" : "n\n";},
    q{my $u = $<; $< = $u; print $< == $u ? "y\n" : "n\n";},
    q{$< = 4242; print "$<\n";},
    q{package Foo; $< = 4243; package main; print "$<\n";},
) { my $r = tap("$src\n"); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
