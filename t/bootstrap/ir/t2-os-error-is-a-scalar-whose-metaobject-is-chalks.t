# ABOUTME: $! is a package scalar in main whose metaobject is Chalk::Impl::OS_ERROR (the MOP plan,
# ABOUTME: docs/plans/2026-12-16): read, errno's message; stored, errno. Read as a number it is refused (a dualvar, not yet).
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
    q{mkdir "/nonexistent/x" or print "e: $!\n";},
    q{$! = 2; print "$!\n";},
    q{$! = 0; print "[$!]\n";},
    q{package Foo; $! = 13; package main; print "$!\n";},
) { my $r = tap("$src\n"); is $r->{verdict}, q{SAME}, $src or diag $r->{why} // explain $r; }

my $r = tap(qq{\$! = 2; print 0+\$!, "\\n";\n});
is $r->{verdict}, q{REFUSED}, q{$! read as a number is refused by name (a dualvar)};
like $r->{why} // q{}, qr{\$! read other than as a string}, q{  its reason};

done_testing;
