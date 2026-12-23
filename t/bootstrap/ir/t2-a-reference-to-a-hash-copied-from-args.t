# ABOUTME: `my ($class, %args) = @_` whose hash is taken a reference to (`\%args`): the callee reads,
# ABOUTME: tests and deletes the caller's own %args through it, as perl's does.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::TapDiff;

for my $case (
    [ 'a hash after a scalar, deleted from by the callee', <<'P' ],
sub kid ($self, $args) { $self->{y} = exists $args->{y} ? delete $args->{y} : 5; return }
sub mk { my ($class, %args) = @_; my $self = {}; kid($self, \%args); return "$class $self->{y} [" . join(',', sort keys %args) . "]" }
print mk('K', y => 1), "\n", mk('K', z => 2), "\n", mk('K', y => 3, a => 1, b => 2), "\n";
P
    [ 'handed on again', <<'P' ],
sub base ($self, $args) { unless (exists $args->{x}) { die "missing\n" } $self->{x} = delete $args->{x}; return }
sub kid ($self, $args) { base($self, $args); $self->{y} = delete $args->{y}; return }
sub mk { my ($class, %args) = @_; my $self = {}; kid($self, \%args); return scalar(keys %args) . "$self->{x}$self->{y}" }
print mk('K', x => 1, y => 2, z => 3), "\n"; eval { mk('K', y => 2) }; print $@;
P
    [ 'the caller\'s own values are copies', <<'P' ],
sub set ($h) { $h->{y} = 9; return }
sub mk { my ($class, %args) = @_; set(\%args); return $args{y} }
my $v = 1; print mk('K', y => $v), $v, "\n";
P
    [ 'an array the same', <<'P' ],
sub take ($r) { return shift $r->@* }
sub mk { my ($class, @rest) = @_; my $first = take(\@rest); return "$first [@rest]" }
print mk('K', 1, 2, 3), "\n";
P
) {
    my ($name, $src) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh "use 5.42.0;\n$src";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare( $pl, inc => [ 'lib', 't/lib' ] );
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}: perl=$r->{perl}{out} chalk=@{[ $r->{llvm}{out} // q() ]}";
}

done_testing;
