# ABOUTME: A sub that stores into $_[1], handed one list of two elements, stores into the list's second:
# ABOUTME: what perl aliases there T2 aliases too, or it refuses the call by name. It never prints the old value.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
require Chalk::CodeGen::Harness::TapDiff;

my %program = (
    'reverse'            => 'my @a = (1, 2); f(reverse @a); say "@a";',
    'sort'               => 'my @a = (2, 1); f(sort { $a <=> $b } @a); say "@a";',
    'grep'               => 'my @a = (1, 2); f(grep { $_ > 0 } @a); say "@a";',
    'a hash flattened'   => 'my %h = (a => 1); f(%h); say $h{a};',
    'an array'           => 'my @a = (1, 2); f(@a); say "@a";',
    'a slice'            => 'my @a = (1, 2, 3); f(@a[1, 2]); say "@a";',
    'an array, a scalar' => 'my @a = (1); my $y = 2; f(@a, $y); say "@a $y";',
);
for my $name ( sort keys %program ) {
    my ( $fh, $path ) = Chalk::Test::Temp->file('.pl');
    print {$fh} "use v5.42;\nsub f { \$_[1] = 9 }\n$program{$name}\n";
    close $fh or die $!;
    my $got = Chalk::CodeGen::Harness::TapDiff->compare( $path, inc => [] );
    my $why = $got->{why} // '';
    my $ok  = $got->{verdict} eq 'SAME' || $got->{verdict} eq 'REFUSED' && $why =~ /passed where a sub writes/;
    ok( $ok, $name ) or diag "$got->{verdict}: $why";
    is( $got->{verdict}, 'SAME', "$name: runs" ) if $name =~ /\Aan? (?:array|slice)/;
}
done_testing;
