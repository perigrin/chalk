# ABOUTME: A read through a reference that died in an eval has no value on the eval's way out:
# ABOUTME: what reads it there is refused by name, not a module lli rejects. B::SoN -> chalk -> lli.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Seventh final audit, tf56: `eval { my $c = join ",", %$n; 1 }` of an array
# reference. The deref's pairs, made in the body past its dying branch, were
# handed to the catch's way, where the unread join was made of them:
# "Instruction does not dominate all uses", lli rejecting the module.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

my ( $v, $why ) = verdict(q{use strict; my $n = [1]; my $v = eval { my $c = join ",", %$n; 1 }; print defined $v ? "v" : "died", "\n";})->@*;
# Refused by name until audit 8; perl's answer since a wrong-kind deref dies
# where it stands (R1).
is( $v, 'SAME', "tf56: perl's answer" ) or diag $why;
# (one read in the body, and a call's value on the way out, as before)
for my $src (
    q{use strict; my $n = {a => 1}; my $v = eval { my $c = join ",", %$n; print "$c\n"; 1 }; print defined $v ? "v" : "died", "\n";},
    q{sub f { die "x\n" if $_[0]; 7 } my $v = eval { my $c = f(1); 1 }; print defined $v ? "v" : "died", "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
