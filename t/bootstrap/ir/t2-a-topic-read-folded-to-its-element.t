# ABOUTME: A $_ B::SoN folds to its element, in a program that writes $_ elsewhere: lowered where nothing the loop runs
# ABOUTME: writes $_, refused by name (or perl's answer) where something may.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class'; no warnings; $src\n"; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{package N { sub new { bless { n => $_[1], in => [] }, $_[0] } sub in { $_[0]{in} } sub add { push $_[0]{in}->@*, $_[1]; return $_[0] } sub n { $_[0]{n} } sub all { my ($s) = @_; return join ",", map { $_->in->@* ? $_->all : $_->n } $s->in->@* } } my $s = " a b "; s/^ // for $s; my $t = N->new(0)->add(N->new(1))->add(N->new(2)->add(N->new(3))); print $t->all, $s, "\n";},
    q{package N { sub new { bless { c => [], id => $_[1] }, $_[0] } sub id { $_[0]{id} } sub ok { my $x = $_[0]; $x->{seen}[0]++; return 1 } sub find { my ($s, $l) = @_; return grep { ref $_ && $_->ok && $_->id > $s->id } @$l } } my @w = (" x"); s/ // for @w; my @l = map { N->new($_) } 1 .. 4; print scalar(N->new(2)->find(\@l)), @w, "\n";},
    q{sub show { return "<$_[0]>" } my @w = ("a", "b"); $_ .= "!" for @w; for ("p", "q") { print show($_), $_ } my @r = map { show($_) . $_ } "x", $w[0]; print "@r@w\n";},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

# WHERE THE BODY'S CALL WRITES $_: perl's answer or a refusal, never another.
for my $src (
    q{sub w { $_ .= "w"; return 1 } my @l = ("a", "b"); my @o; for (@l) { push @o, $_; w(); push @o, $_ } print "@o @l\n";},
    q{sub w { $_ = 9 for @{$_[0]}; return 1 } my @l = (1, 2); for (@l) { print $_; w(\@l); print $_ } print "@l\n";},
    q{sub w { s/a/b/; return 1 } sub v { return w() } my $x = "a"; for ($x, "k") { eval { v() }; print $_ } print "$x\n";},
    q{my $w = sub { $_ .= "c"; return 1 }; my @l = ("a", "b"); my $n = grep { $_ ne "" && $w->() && $_ =~ /c/ } @l; print "$n@l\n";},
    q{class C { field $k = do { $_ = "z"; 1 }; method k () { $k } } my @l = ("a", "b"); for (@l) { print $_; C->new; print $_ } print "@l\n";},
) {
    my $r = tap($src);
    ok $r->{verdict} =~ /\A(?:SAME|REFUSED|SKIP|SON|GAP)\z/, "SAME or refused, $r->{verdict}: $src" or diag explain $r;
}

done_testing;
