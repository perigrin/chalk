# ABOUTME: A class's generated `new` handed a package scalar (or the topic) reads it as it is at the call, as
# ABOUTME: perl does: chalk read it where nothing ran yet, before the store (audit 11, F1: `[]` for perl's `[1]`). == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

# (u3, u5, u6, t5 were right before: in a sub, an element, a copy, a `my`)
while ( my $line = <DATA> ) {
    chomp $line;
    my ( $name, $src ) = split /\t/, $line, 2;
    next unless defined $src;
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $name" ) or diag "$why\n$src";
}

done_testing;

__DATA__
u1	use v5.38; use experimental "class"; class P { field $n :param; method s { "[$n]" } } our $g = 1; my $p = P->new(n => $g); say $p->s;
u2	use v5.38; use experimental "class"; class P { field $n :param; method s { "[$n]" } } our $g = 1; $g = 2 if @ARGV; my $p = P->new(n => $g); say $p->s;
u8	use v5.38; use experimental "class"; class P { field $n :param; method s { "[$n]" } } $_ = 4; my $p = P->new(n => $_); say $p->s;
u11	use v5.38; use experimental "class"; class P { field $n :param; method s { "[$n]" } } package Cfg { our $N = 7 } my $p = P->new(n => $Cfg::N); say $p->s;
t3	use v5.38; use experimental "class"; class P { field $n :param; field $m :param = 0; method s { "$n $m" } } our $g = $ENV{CHALK_NO_SUCH} // 1; my $p = P->new(n => $g, m => $g++); say $p->s;
s11	use v5.38; use experimental "class"; class P { field $n :param; field $m :param; method s { "$n $m" } } our $g = 1; my $p = P->new(n => $g, m => $g++); say $p->s;
u3	use v5.38; use experimental "class"; class P { field $n :param; method s { "[$n]" } } our $g = 1; sub mk { P->new(n => $g) } say mk()->s;
u5	use v5.38; use experimental "class"; class P { field $n :param; method s { "[$n]" } } our @c = (5); my $p = P->new(n => $c[0]); say $p->s;
u6	use v5.38; use experimental "class"; class P { field $n :param; method s { "[$n]" } } our $g = 1; my $p = P->new(n => "$g"); say $p->s;
t5	use v5.38; use experimental "class"; class P { field $n :param; field $m :param = 0; method s { "$n $m" } } my $x = $ENV{CHALK_NO_SUCH} // 1; my $p = P->new(n => $x, m => $x++); say $p->s;
