# ABOUTME: A named sub has one code value, as perl's CV: `\&f`, `can("f")` and each call of them
# ABOUTME: hand back the same one (==, eq, a hash key, through @ISA). B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Seventh final audit, V8 (tn194 to60 to62): `main->can("f1") == \&f1` was
# false and two cans differed -- each made a new code value. (The wire is
# right: NumEq of the call and the Ref of the code constant.)
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{sub f1 { 1 } print main->can("f1") == \&f1 ? "same" : "diff", main->can("f1") == main->can("f1") ? "same" : "diff", "\n";},   # tn194
    q{package P; sub m { 1 } package Q; our @ISA = "P"; package main; print Q->can("m") == P->can("m") ? "same" : "diff", Q->can("m") == \&P::m ? "same" : "diff", "\n";},   # to60
    q{sub f1 { 1 } my %seen; $seen{\&f1}++; $seen{main->can("f1")}++; $seen{\&f1}++; print scalar(keys %seen), "\n";},   # to62
    q{sub f1 { 1 } my $c = main->can("f1"); print "$c" eq "" . \&f1 ? "same" : "diff", "\n";},
    q{sub f1 { 1 } sub g { \&f1 } print g() == g() ? "same" : "diff", "\n";},
    q{sub f1 { 7 } my $c = main->can("f1"); print $c->(), (\&f1)->(), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
