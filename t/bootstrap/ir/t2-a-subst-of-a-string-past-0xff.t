# ABOUTME: An s/// or tr on a string holding a character past 0xFF gives perl's string: /r, in place, by a constant,
# ABOUTME: a capture or a character past 0xFF (its value was a byte string: found compiling T2 with itself).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();


my $say = 'print length($_), ":", join( ",", map { ord } split //, $_ ), "\n" for $r;';
for my $case (
    [ '/r twice, as regex_fn cleans a message', q{my $r = $e =~ s/\A(?:GAP: )?//r =~ s/\n.*//sr;} ],
    [ 'in place',                    q{( my $r = $e ) =~ s/X/--/;} ],
    [ '/gr by a string',             q{my $r = $e =~ s/X/yy/gr;} ],
    [ 'by a capture over it',        q{my $r = $e =~ s/(b.X)/[$1]/r;} ],
    [ 'by a character past 0xFF',    q{my $w = chr($n); my $r = "aXb" =~ s/X/$w/r;} ],
    [ '/er',                         q{my $r = $e =~ s/X/ "<" . length($e) . ">" /er;} ],
    [ 'no match',                    q{my $r = $e =~ s/Q//r;} ],
    [ 'a byte string past ASCII',    q{my $b = "a\xE9X"; my $r = $b =~ s/X/$n/r;} ],
    [ 'tr///r',                      q{my $r = $e =~ tr/a-c/A-C/r;} ],
    [ 'joined after',                q{my $r = "\xE9" . ( $e =~ s/X//r );} ],
) {
    my ( $name, $code ) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh 'use v5.42; my $n = 0xFDD0; my $e = "GAP: aXb" . chr($n) . "XcX\nz"; ' . "$code $say\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
