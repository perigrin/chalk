# ABOUTME: A foreach over a grep walks the element scalars grep handed on: a store into a later
# ABOUTME: element (by the body or a call) is seen, a shift moves nothing. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Found compiling chalk's lib/ (Chalk::IR::ReferenceFlow: `for my $n (grep
# {...} $nodes->@*)`, a body of calls). B::SoN's grep collects its elements'
# places for such a foreach; chalk walks those aliases, not a copy taken at
# grep's exit (a copy is `my @b = grep ...`'s, not a foreach's).
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my @a = (1, 2, 3); my @o; sub f { $a[1] = 9 } for my $x (grep { 1 } @a) { f(); push @o, $x } print "@o\n";},
    q{my @a = (1, 2, 3); my @o; sub f { shift @a } for my $x (grep { 1 } @a) { f(); push @o, $x } print "@o | @a\n";},
    q{package O { sub new { bless { v => $_[1] }, $_[0] } sub v { $_[0]{v} } sub poke { $main::r->[1] = O->new(9) } } }
      . q{package main; our $r = [ O->new(1), O->new(2), O->new(3) ]; my @o; my $m = 'poke'; }
      . q{for my $x ( grep { 1 } $r->@* ) { $x->$m(); push @o, $x->v } print "@o\n";},
    q{my @a = (1, 2, 3, 4); my $n = 0; sub f { $n++ } for my $x (grep { $_ % 2 } @a) { f(); print $x } print " $n\n";},
    # (a ?: of the array and a grep -- Chalk::IR::ReferenceFlow's ADJUST)
    ( map { qq{my \@a = (1, 2, 3); my \@o; my \$c = $_; sub f { \$a[2] = 7 } }
              . q{for my $x ($c ? @a : grep { $_ > 1 } @a) { f(); push @o, $x } print "@o\n";},
            qq{my \@a = (1, 2, 3); my \@o; my \$c = $_; sub f { shift \@a } }
              . q{for my $x ($c ? @a : grep { $_ > 1 } @a) { f(); push @o, $x } print "@o | @a\n";} } 0, 1 ),
    q{my @a = (1, 2, 3); my @o; my $c = 1; sub f { $a[2] = 7 } f(), push @o, $_ for $c ? @a : grep { $_ > 1 } @a; print "@o\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
