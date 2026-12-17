# ABOUTME: A read at a memory version the loop's body made is the body's: not made
# ABOUTME: again at the loop's exit before a call (there its match had failed).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (t2-runtime-strings-are-sized.t: `while (/(..)(..)(..)/g)
# { my (...) = ($1, $2, $3); ( my $b = $c ) =~ s///ge; is(...) } ok(...)` --
# the s/// made again after the loop, on the failed match's $3: stopped).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{sub k { $_[0] } my $src = 'a=4:x\41 b=2:y '; my $n = 0;
        while ($src =~ /(\w)=(\d):(\S+)/g) { my ($name, $d, $c) = ($1, $2, $3); ( my $q = $c ) =~ s/\\\\([0-9A-F]{2})/chr hex $1/ge; print "$name ", length $q, " ", k($d), "\n"; $n++ }
        k(1); print "n=$n\n";}, 'an s///e on a capture in a while//g body, a call after the loop' ],
    [ q{sub k { $_[0] } my $src = 'a=4 b=2 '; my $n = 0;
        while ($src =~ /(\w)=(\d)/g) { my ($name, $d) = ($1, $2); my $u = uc $name; print "$u ", k($d), "\n"; $n++ }
        k(1); print "n=$n\n";}, 'a plain read of the body, a call after the loop' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
