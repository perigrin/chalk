# ABOUTME: a sub's own `my %h` / `my @a` that a closure it makes captures is one storage the
# ABOUTME: sub and the closure share, as perl's -- not refused as a hash or array a closure shares.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (loader-checks-a-place.t, Chalk::IR::Serialize::
# WireInvariant: `my %by = ...; my $say = sub ($id) { $by{$id} ... }`):
# hash_var refused "a hash a closure shares" in the sub that makes the
# closure, though the closure's MakeCell there makes it this sub's own.

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

# (A CLOSURE KEPT AS A VALUE -- captured by another, so its AnonSub stays in
# the sub -- is what reached the refusal: one only called directly did not)
my @same = (
    [ q{use v5.36; sub f ($xs) { my %by = map { ( $_ => 1 ) } @$xs; my $p = sub ($id) { $by{$id} ? 1 : 0 }; my $q = sub ($id) { $p->($id) + 2 }; return join ",", map { $q->($_) } qw(a b c) } print f([qw(a c)]), "\n";},
      'a hash read by a closure another closure captures' ],
    [ q{use v5.36; sub f () { my @l; my $p = sub ($v) { push @l, $v }; my $q = sub ($v) { $p->($v * 2) }; $q->(1); $q->(2); push @l, 9; return "@l" } print f(), "\n";},
      'an array written by a closure another closure captures, and by the sub' ],
    [ q{use v5.36; sub f ($xs) { my %by = map { ( $_ => 1 ) } @$xs; my $has = sub ($k) { $by{$k} ? 1 : 0 }; return join ",", map { $has->($_) } qw(a b c) } print f([qw(a c)]), "\n";},
      'a hash read by a closure the sub makes' ],
    [ q{use v5.36; sub f () { my %n; my $add = sub ($k) { $n{$k}++ }; $add->("x"); $add->("x"); $n{y} = 5; return join ",", map { "$_=$n{$_}" } sort keys %n } print f(), "\n";},
      'a hash both the closure and the sub write' ],
    [ q{use v5.36; sub f () { my @l; my $push = sub ($v) { push @l, $v }; $push->(1); $push->(2); push @l, 3; return "@l" } print f(), "\n";},
      'an array both the closure and the sub write' ],
    [ q{use v5.36; sub f ($n) { my %s; my $mark = sub ($k) { $s{$k} = 1 }; $mark->($_) for 1 .. $n; return scalar keys %s } print f(2), f(3), "\n";},
      'each call has its own hash' ],
);

for my $case (@same) {
    my ($src, $name) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
