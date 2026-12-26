# ABOUTME: The lattice asked by type name, for tests: below, joined, met, is_type, names.
# ABOUTME: A name that is no type is below nothing, and nothing is below it.
use v5.42.0;
use utf8;
use experimental 'class';
use Chalk::MOP::Type;

class Chalk::Test::Types {
    sub is_type ($name) { return defined eval { Chalk::MOP::Type->named($name) } ? 1 : 0 }

    sub below ( $l, $r ) {
        return 0 unless is_type($l) && is_type($r);
        return Chalk::MOP::Type->named($l)->is_subtype( Chalk::MOP::Type->named($r) ) ? 1 : 0;
    }

    sub joined ( $l, $r ) { return Chalk::MOP::Type->named($l)->join( Chalk::MOP::Type->named($r) )->name }
    sub met    ( $l, $r ) { return Chalk::MOP::Type->named($l)->meet( Chalk::MOP::Type->named($r) )->name }

    # table() -> [type, another, is the first below the second, their join, their meet] ...
    sub table () {
        open my $fh, '<', 't/data/type-lattice.tsv' or die "t/data/type-lattice.tsv: $!\n";
        my @rows;
        while ( my $line = <$fh> ) {
            chomp $line;
            push @rows, [ split /\t/, $line ];
        }
        return @rows;
    }

    sub names () {
        my %n = map { ( $_->[0] => 1 ) } table();
        return sort keys %n;
    }
}
