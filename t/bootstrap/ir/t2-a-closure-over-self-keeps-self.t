# ABOUTME: A method whose closure captures $self reads $self after it as before:
# ABOUTME: the invocant, not undef (`$self->one` past `sub { $self->one(...) }`).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (wire-check-a-value-in-its-callers-context-is-a-subs-value.t:
# WireCheck's _shared_aggregate_read_before_a_call, its closures over $self).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use 5.42.0; use experimental "class"; class W { field $k :param; method one($n) { return $n + $k } method run() { my $x = $self->one(1); my $call = sub ($id) { return $self->one($id) }; return $x + $self->one(2) + $call->(3) } } print W->new(k => 1)->run, "\n";}, 'read, captured, read again' ],
    [ q{use 5.42.0; use experimental "class"; class W { field $k :param; method one($n) { return $n + $k } method run() { my $x = $self->one(1); my $call = sub ($id) { return $self->one($id) }; return $x + $self->one(2) } } print W->new(k => 1)->run, "\n";}, 'read, captured by a closure never called, read again' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
