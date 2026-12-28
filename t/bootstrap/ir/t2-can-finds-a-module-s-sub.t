# ABOUTME: can() through T2 finds a followed module's sub nothing else calls: the
# ABOUTME: name it asks for reaches that sub, so the sub is loaded, not pruned.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();
use Chalk::CodeGen::Harness::AuditProbe ();

my $lib = Chalk::Test::Temp->dir;
{ open my $fh, '>', "$lib/R.pm" or die $!; print $fh "package R; sub new { bless {}, shift } sub name { 1 } sub other { 2 } 1;\n" }

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.t');
    print $fh "use lib '$lib'; use R;\n$src"; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $body (
    q{print R->can("name") ? "ok\n" : "not ok\n";},
    q{print R->can("nope") ? "not ok\n" : "ok\n";},
    q{my $m = $ENV{M} // "other"; print R->can($m) ? "ok\n" : "not ok\n";},
    q{my $o = R->new; print $o->can("name") ? "ok\n" : "not ok\n";},
    # a constant sub is a sub of its stash, with no graph on the wire (audit 8 R27)
    q{use constant NAME => "n"; print NAME eq "n" && __PACKAGE__->can("NAME") ? "ok\n" : "not ok\n";},
) {
    my $r = tap("$body\n");
    is $r->{verdict}, 'SAME', "as perl through T2: $body" or diag $r->{why} // explain $r;
}

# BY A NAME NOT KNOWN HERE can() answers from the stash by name: what it hands
# back is called where the program loads that sub; an unreached sub's body is
# not loaded, and a call of it stops, saying so.
my $r = tap(q{my $m = $ENV{M} // "name"; my $c = R->can($m); print $c->(), R->name, "\n";} . "\n");
is $r->{verdict}, 'SAME', 'a call of what can() handed back by a computed name, its sub loaded' or diag $r->{why} // explain $r;
{
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh qq{use lib '$lib'; use R;\n}, q{my $m = $ENV{M} // "other"; my $c = R->can($m); print $c->(), "\n";}, "\n"; close $fh;
    my ( $verdict, $why ) = Chalk::CodeGen::Harness::AuditProbe::run_probe($pl)->@*;
    is $verdict, 'LOUD', '... and one not loaded: stopped';
    like $why, qr/a sub can\(\) handed back was called, and its body is not loaded/, '... saying why';
}

# A METHOD CALLED ON $self IN A PARENT CLASS runs the object's own class's,
# which nothing else may call (Chalk::IR::Node's all_made_the_same).
{ open my $fh, '>', "$lib/K.pm" or die $!; print $fh q{use v5.42; use experimental 'class';
class K { method kind () { return "base" } method say_kind () { return "<" . $self->kind . ">" } }
class K::Mid :isa(K) { }
class K::Leaf :isa(K::Mid) { method kind () { return "leaf" } }
} }
{
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh qq{use lib '$lib'; use K;\n}, q{print $_->new->say_kind, "\n" for qw(K K::Mid K::Leaf);}, "\n"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', "a parent's method calls the override below it" or diag $r->{why} // explain $r;
}

# A METHOD NAMED BY A VALUE (`$self->$how(...)`) may be any a string in running
# code names: T2's own Choices walks [ _at_its_branch => @c ], [ _split => @c ].
{ open my $fh, '>', "$lib/V.pm" or die $!; print $fh q{use v5.42; use experimental 'class';
class V {
    method _p ($k) { return "p$k" }
    method _q ($k) { return $self->_r("q$k") }
    method _r ($k) { return "<$k>" }
    method go () { my @o; for my $t ( [ _p => 1, 2 ], [ _q => 3 ] ) { my ( $how, @c ) = @$t; push @o, $self->$how($_) for @c } return "@o" }
}
} }
{
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh qq{use v5.42; use lib '$lib'; use V;\n}, q{print V->new->go, "\n";}, "\n"; close $fh;
    my ( $verdict, $why ) = Chalk::CodeGen::Harness::AuditProbe::run_probe($pl)->@*;
    is $verdict, 'SAME', 'a method named by a value, its name a string in the module' or diag $why;
}

done_testing;
