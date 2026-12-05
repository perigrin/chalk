# ABOUTME: A foreach or map alias of a hash's value whose entry the body deletes keeps perl's value (the SV
# ABOUTME: lives on): perl's answer or a refusal by name, never the entry's undef. B::SoN -> chalk -> lli.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Audit 8 (f8-b): `for my $e (values %x) { delete $x{k}; print $e }` printed
# undef for perl's 1 -- chalk's alias of a hash value is the entry, looked up
# where it is read; perl's is the value's SV, which a delete does not free
# while the alias holds it. Probes trt001-trt005.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

while ( my $line = <DATA> ) {
    chomp $line;
    my ( $name, $src ) = split /\t/, $line, 2;
    next unless defined $src;
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /GAP: /, "perl's answer or a refusal by name: $name" ) or diag "$v $why\n$src";
}

done_testing;

__DATA__
trt001	my %x = (k => 1); for my $e (values %x) { delete $x{k}; print $e // "u", "\n" }
trt002	my %x = (k => 1); for (values %x) { delete $x{k}; print $_ // "u", "\n" }
trt003	my %x = (k => 1); sub d { delete $x{k} } for my $e (values %x) { d(); print $e // "u", "\n" }
trt004	my %x = (k => 1); for my $e (values %x) { delete $x{k}; $x{k} = 5; print $e // "u", " $x{k}\n" }
trt005	my %x = (k => 1); for my $e ($x{k}) { delete $x{k}; print $e // "u", "\n" }
map-delete	my %x = (k => 1); print map({ delete $x{k}; $_ // "u" } values %x), "\n";
call-delete	my %x = (k => 1); sub g { delete $x{k}; print $_[0] // "u", "\n" } g(values %x);
