# ABOUTME: An anonymous sub called through a code value inside a sub's foreach, map or grep over $_ sees the
# ABOUTME: pass's element as $_ (audit 16, class B). B::SoN -> chalk -> lli == perl, or refused by name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# The program's reads of $_ were counted over the graphs direct calls reach,
# and an anon sub's body is reached by none: its `print $_` went uncounted,
# the alias was lowered as a no-op, and it printed `[][]` for perl's `[1][2]`.
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{sub run { my $c = shift; for (1, 2) { $c->() } } run(sub { print "[$_]" }); print "\n";},
    q{my $c = sub { print "[$_]" }; sub run { $c->() for 1, 2 } run(); print "\n";},
    q{sub run { my $c = shift; $c->() for 1, 2 } run(sub { print "[$_]" }); print "\n";},
    q{sub run { my $c = shift; my @a = ("a", "b"); $c->() for @a; print "[@a]" } run(sub { $_ .= "!" }); print "\n";},
    q{sub run { my $c = shift; my @r = map { $c->() } 1, 2; print "[@r]" } run(sub { $_ * 3 }); print "\n";},
    q{sub run { my $c = shift; my @r = grep { $c->() } 1, 2, 3; print "[@r]" } run(sub { $_ % 2 }); print "\n";},
    q{my %h = (k => sub { print "[$_]" }); sub run { $h{k}->() for 1, 2 } run(); print "\n";},
    q{sub run { my $c = shift; for (1, 2) { &$c } } run(sub { print "[$_]" }); print "\n";},
    q{sub apply(&@) { my $c = shift; $c->() for @_; return } my @a = ('a', 'b'); apply { $_ .= '!' } @a; print "[@a]\n";},
    q{sub first(&@) { my $c = shift; for (@_) { return $_ if $c->() } return undef } my @a = ('a', 'b'); my $f = first { $_ eq 'b' } @a; print "[$f][@a]\n";},
    q{sub mymap(&@) { my $c = shift; my @r; push @r, $c->() for @_; return @r } my @a = (1, 2); my @m = mymap { $_ * 2 } @a; print "[@m][@a]\n";},
    # and where it was right: a direct call, and a dynamic call at top level
    q{sub f { print "[$_]" } sub run { for (1, 2) { f() } } run(); print "\n";},
    q{my $c = sub { print "[$_]" }; for (1, 2) { $c->() } print "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok $v eq 'SAME' || $v eq 'REFUSED', "perl's answer or refused: $src" or diag "$v $why";
}

done_testing;
