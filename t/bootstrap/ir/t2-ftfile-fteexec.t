# ABOUTME: -f and -x through T2: a plain file, an executable one -- 1, '' for
# ABOUTME: something else there, undef for nothing: B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use POSIX ();

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

# NEITHER WAS LOWERED ("Call builtin ftfile"): chalk's tests ask
# `-f 'Makefile.PL'`, `-x $lli`.
sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $dir = Chalk::Test::Temp->dir;
open my $f, '>', "$dir/plain" or die $!; print $f "x\n"; close $f;
open my $x, '>', "$dir/run" or die $!; print $x "#!/bin/sh\n"; close $x; chmod 0755, "$dir/run";
POSIX::mkfifo("$dir/fifo", 0600) or die "mkfifo: $!";

my $show = q{sub sh ($v) { defined $v ? ( $v ? "1" : "''" ) : "u" }};
for my $src (
    qq{use v5.36; $show print join(" ", map { sh(-f "$dir/\$_") } qw(plain run fifo none)), " ", sh(-f "$dir"), "\\n";},
    qq{use v5.36; $show print join(" ", map { sh(-x "$dir/\$_") } qw(plain run fifo none)), " ", sh(-x "$dir"), "\\n";},
) {
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

done_testing;
