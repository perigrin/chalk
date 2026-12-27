# ABOUTME: T2 compiles Chalk's own wire reader (Chalk::Sereal::Decoder), and the compiled reader reads a
# ABOUTME: wire B::SoN wrote, its own program's, as it does under perl: the first stage of T2 compiling itself.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Pipeline;
use Chalk::CodeGen::Harness::LLI;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
my $LLI = Chalk::CodeGen::Harness::LLI->lli;

my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
print $fh <<'PROGRAM';
use v5.42;
use lib 'lib';
use Chalk::Sereal::Decoder;
open my $h, '<:raw', $ARGV[0] or die "cannot open the wire\n";
my $wire = do { local $/; <$h> };
my $w = Chalk::Sereal::Decoder->new->decode($wire);
print join( ' ', sort keys $w->%* ), "\n";
for my $name ( sort keys $w->{methods}->%* ) {
    print $name;
    print ' ', $_->{op}, ':', $_->{stamp} ? $_->{stamp}->name : '' for $w->{methods}{$name}{nodes}->@*;
    print "\n";
}
PROGRAM
close $fh;

my $wire = qx($^X -Ilib -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
my ( $wh, $wf ) = Chalk::Test::Temp->file('.wire');
binmode $wh;
print $wh $wire;
close $wh;

my ( $units, undef, undef, $err ) = Chalk::CodeGen::Pipeline->new->run_detail( $wire,
    sub ( $graphs, $mop ) { [ 'main::__PROGRAM__', $graphs->{'main::__PROGRAM__'}->returns->[0] ] }, program_mode => 1 );
my $unit = $units->[0] // {};
ok $unit->{ok}, 'T2 compiles the reader' or diag $err // $unit->{err} // '';
my ( $lh, $ll ) = Chalk::Test::Temp->file('.ll');
print $lh $unit->{ll} // '';
close $lh;

my $want = qx($^X -Ilib $pl $wf 2>&1);
like $want, qr/^Chalk::Sereal::Decoder::item .*Call:/m, 'perl reads the wire of the reader itself';
is qx($LLI $ll $wf 2>&1), $want, 'the compiled reader reads the same';

done_testing;
