# ABOUTME: `scalar qx(CMD)` passed to a sub is all the command printed, one
# ABOUTME: argument; a qx in a list stays refused: B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# A QX AN ARGUMENT was refused as a list whatever its context: chalk's tests
# write `is(scalar qx(lli ...), $want, $name)`. The wire stamps a qx in a
# list List; one in scalar context is a Str.
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $case (
    [ q{sub f { print scalar(@_), "|$_[0]" } f(scalar qx(printf 'a\nb\n'));}, 'SAME', 'scalar qx, a sub\'s argument' ],
    [ q{sub g { return scalar qx(printf 'a\nb\n') } my $x = g(); print $x;}, 'SAME', 'scalar qx, a sub\'s return' ],
    [ q{sub quiet { local $?; return 1 } quiet(); print scalar qx(echo a);}, 'SAME', 'a $? put back, never read' ],
    [ q{my $o = qx(false); print $?, "\n";}, 'REFUSED', '$? read: refused' ],
    [ q{sub f { print scalar(@_), "\n" } f(qx(printf 'a\nb\n'));}, 'REFUSED', 'qx in a list: refused' ],
) {
    my ( $src, $want, $what ) = @$case;
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, $want, $what ) or diag "$v $why";
}

done_testing;
