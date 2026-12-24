# ABOUTME: `f($r->{a})` where f does `local $r->{a}`: its $_[0] stays the scalar saved, not the new one perl puts there.
# ABOUTME: T2 keeps one cell for both, so it refuses that by name, and never prints the wrong one.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();


sub ran ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = ran( <<'EOP' );
my $r = { a => 1 }; sub f { local $r->{a}; $r->{a} = "in"; return $_[0] . $r->{a} } print f($r->{a}), " $r->{a}\n";
EOP
is $r->{verdict}, 'REFUSED', q{the element localized, and its argument read after};
like $r->{why}, qr{a local of a hash element}, q{by name};

$r = ran( <<'EOP' );
my %h = (a => 1); sub f { local $h{a} = 5; $h{a}++; return $_[0] . $h{a} } print f($h{a}), " $h{a}\n";
EOP
is $r->{verdict}, 'REFUSED', q{the same of a `my` hash};

$r = ran( <<'EOP' );
use v5.42; sub g ($r) { local $r->{k} = 9; $r->{k} } sub all ($x, @y) { return $x ? g($x) : "n" } sub f { my %g = (a => { k => 1 }, b => { k => 2 }); my $o = ""; for my $k (sort keys %g) { $o .= all($g{$k}) . $g{$k}{k} } my $w = \%g; $o . join ",", sort keys %$w } print f(), "\n";
EOP
is $r->{verdict}, 'SAME', q{a callee that localizes an element of another hash};

done_testing;
