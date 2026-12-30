# ABOUTME: A `:param` field has the type of what its one constructor call gives it,
# ABOUTME: and so has a call of its :reader.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::IR::Loader;
use Chalk::Test::FlowCase qw(wire_of);

my $graphs = Chalk::IR::Loader->load( wire_of(<<'P') );
use experimental 'class'; no warnings;
class Pair { field $left :param :reader; field $right :param :reader }
my $p = Pair->new( left => 3, right => 4 ); print $p->left + $p->right, "\n";
P

subtest 'a Scalar :param field narrows to its constructor argument' => sub {
    my $g = $graphs->{'main::__PROGRAM__'} or die 'no driver graph';

    my @calls = grep { $_->operation eq 'Call'
                       && ($_->name // '') =~ /^(left|right)$/ } $g->nodes->@*;
    ok scalar(@calls) >= 2, 'found the :reader calls' or diag 'no reader calls';

    for my $c (@calls) {
        is $c->stamp_name, 'Int',
            ($c->name // '?') . " returns Int, not Scalar -- ctor passed an Int";
    }
};

subtest 'no Coerce from an un-narrowed Scalar survives' => sub {
    my @bad;
    for my $name (sort keys $graphs->%*) {
        my $g = $graphs->{$name};
        next unless ref $g && $g->can('nodes');
        next unless $name =~ /\A(?:main::|Pair::(?:left|right)\z)/;   # (the constructor makes its arguments' names text)
        for my $n ($g->nodes->@*) {
            next unless $n->operation eq 'Coerce';
            push @bad, "$name: Coerce[" . ($n->from_repr // '?') . ' -> '
                     . ($n->to_repr // '?') . ']'
                if ($n->from_repr // '') eq 'Scalar';
        }
    }
    is_deeply \@bad, [], 'no Coerce[Scalar -> *] in user code'
        or diag join "\n", @bad;
};

done_testing;
