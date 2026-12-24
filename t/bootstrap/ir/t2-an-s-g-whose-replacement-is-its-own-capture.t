# ABOUTME: an s///g whose whole replacement is a capture (`s/\\(.)/$1/g`) reads each match's own; a comparison in a
# ABOUTME: s///ge replacement is no effect; and `substr(...) =~ s///r` stores nothing, whatever the substr is of.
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

same( <<'EOP', q{a `my` subject} );
use v5.42; sub f ($s) { $s =~ s/\\(['\\])/$1/g; $s } print f("a\\'b\\\\c"), "\n";
EOP

same( <<'EOP', q{an `eq` in an s///ge} );
use v5.42; sub f ($n) { my $id = $n; $id =~ s/([^A-Za-z0-9])/ $1 eq '_' ? '__' : sprintf( '_%02X', ord $1 ) /ge; "\@g_$id" } print f('$a::b_c'), " ", f('$a_b::c'), " ", f("abc"), "\n";
EOP

same( <<'EOP', q{s///r of a substr, of a variable and an element} );
use v5.42; my $s = "hello world"; my $t = substr($s, 6) =~ s/o/0/r; print "$t $s\n"; my @a = ("foo bar"); my $u = substr($a[0], 0, 3) =~ s/o/0/gr; print "$u @a\n";
EOP

done_testing;
