# uses that no one type fits want nothing, and the value is what it was
use v5.44;
sub count ($node, $seen) {
    #: $node  HashRef
    return 0 if $seen->{$node}++;
    my $n = 1;
    $n += count($_, $seen) for $node->{kids}->@*;
    return $n;
}
my $leaf = { kids => [] };
my $all = count({ kids => [$leaf, $leaf] }, {});
