# ABOUTME: The parent of every analysis of T1 (Types, Ownership): what one must define.
# ABOUTME: An analysis reads the graphs of a whole program and answers questions about them.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::IR::Analysis {

    # run(\%graphs, ...) -> what the analysis found. $graphs: name => Chalk::IR::Graph.
    sub run ( $class, $graphs, @ ) { die "$class defines no run\n" }
}

1;
