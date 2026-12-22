# ABOUTME: A module's method B::SoN refuses, which no running code may call, stays in its stash by
# ABOUTME: name (can() finds it) and is not lowered: a can() of another name runs as under perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (t/bootstrap/ir/graph-no-body-stmts.t: Graph->can(...)
# made T2 lower every method of every class, Graph::component -- refused in
# its module -- with them: "sub ... has no Return").

my $dir = Chalk::Test::Temp->dir;
{
    open my $m, '>', "$dir/RefusedMethodMod.pm" or die $!;
    print $m <<'EOF';
use v5.42; use experimental 'class';
class RefusedMethodMod {
    method fine { return 1 }
    method bad ($x) { return \&$x }
}
1;
EOF
    close $m;
}
my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare( $pl, inc => [$dir] );
}

my $r = tap(q{use v5.42; use RefusedMethodMod; my $o = RefusedMethodMod->new; print $o->can('fine') ? "fine\n" : "none\n"; print $o->fine, "\n";});
is $r->{verdict}, 'SAME', 'a can() of another name' or diag $r->{why} // explain $r;

$r = tap(q{use v5.42; use RefusedMethodMod; my $o = RefusedMethodMod->new; print $o->can('nope') ? "yes\n" : "no\n";});
is $r->{verdict}, 'SAME', 'a can() of a name no class has' or diag $r->{why} // explain $r;

# NEVER WRONG: a can() of the refused one's name, or a call of it.
for my $p (
    q{use v5.42; use RefusedMethodMod; my $o = RefusedMethodMod->new; print $o->can('bad') ? "yes\n" : "no\n";},
    q{use v5.42; use RefusedMethodMod; my $o = RefusedMethodMod->new; my $m = 'ba' . (@ARGV ? 'x' : 'd'); print $o->can($m) ? "yes\n" : "no\n";},
    q{use v5.42; use RefusedMethodMod; my $o = RefusedMethodMod->new; print ref $o->bad('main::x'), "\n"; sub x { 1 }},
) {
    $r = tap($p);
    isnt $r->{verdict}, 'DIFFERS', 'the refused method asked of or called: never a wrong answer' or diag explain $r;
}

done_testing;
