# ABOUTME: Chalk::IR::Analysis::Ownership says which calls are quiet: they end no value their caller holds, as
# ABOUTME: the sub they run stores nothing. A caller may borrow across one.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::IR::Analysis::Ownership;
use Chalk::IR::Loader;

my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
print $fh <<'P';
use v5.42;
use feature 'class'; no warnings;
our $count = 0;
class P { field $x :param; field @l; method x { return $x } method len { return scalar @l }
    method put ($n) { push @l, $n; return $self } method name { return "P$x" } method both { return $self->x + $self->len } }
class Q { method name { $main::count++; return 'Q' } }
sub reads ($h) { return $h->{k} }
sub stores ($h) { $h->{k} = 1; return 2 }
sub global { $count = 5; return 1 }
sub removes ($h) { delete $h->{k}; return 1 }
sub shifts ($l) { return shift @$l }
sub shifts_deref ($l) { return shift $l->@* }
sub deep ($h, $n) { return $n ? deep($h, $n - 1) : $h->{k} }
sub through ($h) { return stores($h) }
sub local_only ($h) { my $y = $h->{k}; $y .= 'z'; return $y }
sub dies ($h) { die "x\n" if $h->{k}; return 1 }
sub named ($o, $m) { return $o->$m }
sub back ($c) { return $c->(1) }
my $p = P->new( x => 1 );
my %h = ( k => 3 );
my @l = ( 1, 2 );
print reads( \%h ), stores( \%h ), global(), shifts( \@l ), shifts_deref( \@l ), deep( \%h, 2 ), through( \%h ), local_only( \%h );
print eval { dies( {} ) }, named( $p, 'x' ), back( sub ($i) { $main::count = $i } ), removes( \%h );
print $p->x, $p->len, $p->put(3)->name, $p->both, Q->new->name, "\n";
P
close $fh;

my $wire = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>$pl.err);
my $graphs = Chalk::IR::Loader->load($wire);
my $own = Chalk::IR::Analysis::Ownership->run($graphs);
my %got;
for my $g ( values %$graphs ) {
    for my $c ( grep { $_->operation eq 'Call' && $_->is_sub_call } $g->component ) {
        my $n = ( $c->name // ( $c->dispatch_kind eq 'indirect' ? 'a closure' : 'at run time' ) ) =~ s/.*:://r;
        $got{$n} //= $own->quiet($c) ? 1 : 0;
    }
}
my %want = (
    reads => 1, deep => 1, x => 1, len => 1, both => 1,
    stores => 0, global => 0, removes => 0, shifts => 0, shifts_deref => 0, through => 0, put => 0,
    name => 0,    # (P's stores nothing, Q's does)
    new => 0,
);
for my $n ( sort keys %want ) { is( $got{$n}, $want{$n}, "$n: " . ( $want{$n} ? 'quiet' : 'not quiet' ) ) }
ok( !$got{'at run time'}, 'a method named at run time: not quiet' );
ok( !$got{'a closure'},   'a closure from elsewhere: not quiet' );
done_testing;
