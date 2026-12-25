# ABOUTME: `map { $_->op eq 'A' && $_->s ? $_->in->@* : $_ } @n`: a block one way of which is a list gives its items,
# ABOUTME: the other its one value.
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
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class N { field $op :param; field @in; field $s :param = undef; method op () { $op } method s () { $s } method add ($x) { push @in, $x; $self } method in () { return \@in } } sub parts (@n) { my @p = map { $_->op eq "A" && !defined $_->s ? $_->in->@* : $_ } @n; return scalar(@p) . join ",", map { ref $_ ? $_->op : $_ } @p } print parts(N->new(op => "A")->add(1)->add(2), N->new(op => "B")->add(7), N->new(op => "A", s => 1), N->new(op => "A")), "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class N { field $op :param; field @in; field $s :param = undef; method op () { $op } method s () { $s } method add ($x) { push @in, $x; $self } method in () { return \@in } } sub parts ($c, @n) { my @p = ($c, map { $_->op eq "A" && $_->s ? $_->in->@* : $_->op } @n); push @p, 9; return "@p" } print parts(5, N->new(op => "A", s => 1)->add(1)->add(2), N->new(op => "B"), N->new(op => "A")), "\n";
},
    q{my $ev = eval { die "x\n" if @ARGV; 1 };
sub ok ($x) { $x > 1 } sub g (@n) { my %h = map { ok($_) && $_ < 4 ? ("k$_" => $_) : "o$_" => 0 } @n; my @a = ([1, 2]); my @p = map { ok($_) && $_ < 4 ? $a[0]->@* : $_ } @n; $_++ for @p; return join(",", @p, "$a[0]->@*") } print g(1, 2, 3, 4), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
