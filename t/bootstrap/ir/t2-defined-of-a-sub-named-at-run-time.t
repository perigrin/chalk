# ABOUTME: `defined &$n` / `defined &{"name"}` asks the stash where it runs (B::SoN's
# ABOUTME: sub_defined): a code value's sub, or the sub of that name -- not the name's definedness.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

# Eighth final audit, R27 (trq025 trs384), and ttn208.
for my $src (
    q{my $n = "nope"; { no strict "refs"; print defined &$n ? "d" : "u", "\n" }},
    q{my $n = "nope"; print defined &{"nope"} ? "d" : "u", defined &nope ? "d" : "u", "\n";},
    q{use strict; sub yes { 1 } my $n = "yes"; my $m = "main::yes"; my $q = "::yes"; print defined &$n ? "d" : "u", defined &$m ? "d" : "u", defined &$q ? "d" : "u", "\n";},
    q{use strict; package P { sub f { 1 } } my $n = "P::f"; my $o = "P::g"; print defined &$n ? "d" : "u", defined &$o ? "d" : "u", "\n";},
    q{use strict; sub mk { 1 } my $c = \&mk; print defined &$c ? "def" : "undef", "\n";},
    q{use strict; my $n; print defined &$n ? "d" : "u", "\n";},
    # in an && arm (IO::Handle::constant's shape): asked there, not pinned twice
    q{sub SEEK_SET { 0 } sub c { no strict 'refs'; my $name = shift; (($name =~ /^SEEK/) && defined &{$name}) ? "y" : "n" } print c("SEEK_SET"), c("SEEK_X"), c("x"), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
