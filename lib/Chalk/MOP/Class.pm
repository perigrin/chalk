# ABOUTME: Compile-time metaobject for a class declaration.
# ABOUTME: Owns fields, methods, subs, imports, and ADJUST blocks declared on this class.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::MOP::Field;
use Chalk::MOP::Method;
use Chalk::MOP::Sub;
use Chalk::MOP::Import;
use Chalk::MOP::Phaser::Adjust;
use Chalk::MOP::Phaser::FieldInit;

class Chalk::MOP::Class {
    field $name        :param :reader;
    field $superclass  :param :reader = undef;
    field $parent_name :param :reader = undef;
    # [ the names in its @ISA, in order ]; undef where they are not known
    field $parents     :param :reader = undef;
    # its methods are looked for by C3 (`use mro 'c3'` in it), not depth first
    field $is_c3       :param :reader = false;
    field $mop         :param :reader;
    # A class of the class feature (`class Name { }`), told from a plain
    # package: one with no fields and no methods of its own (an empty
    # `class Child :isa(Base) { }`) is still a class whose `new` constructs.
    field $is_class    :param :reader = false;
    field @fields;
    field @methods;
    field @subs;
    field @imports;
    field @adjust_blocks;
    field @class_scope_vars;
    field @statements;
    field @use_constants;

    # Sealed flag: set by Chalk::MOP::seal() when parse-time accumulation
    # ends. Every declare_* guards on it — the post-parse read surface
    # (what the LLVM backend's class registry is built from) must not
    # silently grow.
    field $sealed = false;

    method is_sealed() { return $sealed }
    method seal()      { $sealed = true; return }

    method _assert_unsealed($what) {
        die "Chalk::MOP::Class: $what on sealed class '$name' -- "
          . "construction ended at seal()" if $sealed;
        return;
    }

    method fields()        { return @fields }

    # fields_above() -> how many fields its parents have: perl numbers a class's own after them.
    method fields_above() {
        return 0 if !defined $parent_name || !length $parent_name;
        my $parent = $mop->for_class($parent_name) // return 0;
        return $parent->fields_above + scalar( $parent->fields );
    }
    method methods()       { return @methods }
    method subs()          { return @subs }
    method imports()       { return @imports }
    method adjust_blocks() { return @adjust_blocks }
    method class_scope_vars() { return @class_scope_vars }
    method statements()       { return @statements }
    method use_constants() { return @use_constants }

    # UNLOADED: a followed module's subs the program never reaches -- named in
    # its stash (can() answers by name), their bodies not loaded.
    field @unloaded;
    method unloaded() { return @unloaded }
    # ITS OVERLOADING BY METHOD NAME (B::SoN's `overloads`): `use overload`
    # key => the method's name, resolved on the operand's class (audit 8 R25).
    field %overloads;
    method overloads() { return %overloads }
    # its fallback: true (an op with no handler is the plain op), or not
    field $overload_fallback = false;
    method overload_fallback() { return $overload_fallback }
    method declare_overload_fallback() { $self->_assert_unsealed('declare_overload_fallback'); $overload_fallback = true }
    # ITS CONSTRUCTOR (B::SoN's `constructor`, K::new: built from this MOP's
    # construction protocol): a Chalk::MOP::Sub that reads @_.
    field $constructor = undef;
    method constructor() { return $constructor }
    method declare_constructor($sub) { $self->_assert_unsealed('declare_constructor'); $constructor = $sub }
    # ITS FIELD SETUP (B::SoN's `init_fields`, K::__INITFIELDS: perl's
    # initfields), which its constructor calls and a subclass's setup calls
    # first: a Chalk::MOP::Sub that reads @_.
    field $field_setup = undef;
    method field_setup() { return $field_setup }
    method declare_field_setup($sub) { $self->_assert_unsealed('declare_field_setup'); $field_setup = $sub }
    method declare_overload($key, $method_name) {
        $self->_assert_unsealed('declare_overload');
        $overloads{$key} = $method_name;
    }
    method declare_unloaded($sub_name) {
        $self->_assert_unsealed('declare_unloaded');
        push @unloaded, $sub_name;
        return;
    }

    # ITS SYMBOLS: what the package's stash holds, by name -- each a record of
    # the slots its glob fills (code, scalar, array, hash, io; code_from for
    # a sub imported from another package; package for a nested `Foo::`).
    # Names whose presence is not known (the toolchain made them before the
    # program compiled) are answered neither way; with no table given at all
    # (undef), nothing is claimed.
    field $symbols;
    field $symbols_unknown = {};

    method knows_symbols() { return defined $symbols ? true : false }

    method declare_symbols($table, $unknown) {
        $self->_assert_unsealed('declare_symbols');
        my %t;
        for my $n ( keys $table->%* ) { $t{$n} = $table->{$n} }
        $symbols = \%t;
        my %u;
        for my $n ( $unknown->@* ) { $u{$n} = 1 }
        $symbols_unknown = \%u;
        return;
    }

    # has_symbol($name) -> 1 there, 0 not there, undef not known.
    method has_symbol($n) {
        return undef unless defined $symbols && !$symbols_unknown->{$n};
        return exists $symbols->{$n} ? 1 : 0;
    }

    method symbol($n)     { return defined $symbols ? $symbols->{$n} : undef }
    method symbol_names() { return defined $symbols ? sort keys $symbols->%* : () }
    method symbols_unknown() { return sort keys $symbols_unknown->%* }

    # THE STASH IS THIS CLASS, SEEN AS A HASH (perigrin: a stash is a container
    # whose metaobject is its package's Class): `exists $Foo::{x}` asks it
    # whether the package has the symbol. An entry's value is a glob, whose
    # slots are the stash's: only its truth is answered (the compiler lets a
    # program read no more of it). A name the Class cannot answer, and a
    # change to the stash at run time, stop the program by name.
    method EXISTS($key) {
        my $has = $self->has_symbol($key);
        return $has if defined $has;
        return _refuse("whether ${name}:: holds $key (its presence is not known: the toolchain made it, or no symbol table was given)");
    }

    method FETCH($key) {
        my $has = $self->has_symbol($key);
        return $has ? 1 : undef if defined $has;
        return _refuse("whether ${name}:: holds $key (its presence is not known: the toolchain made it, or no symbol table was given)");
    }

    method STORE($key, $value) { return _refuse("a store into the stash ${name}:: (a change to the MOP at run time)") }
    method DELETE($key)        { return _refuse("a delete from the stash ${name}:: (a change to the MOP at run time)") }
    method CLEAR()             { return _refuse("the stash ${name}:: emptied or assigned whole (a change to the MOP at run time)") }
    method FIRSTKEY()          { return _refuse("the keys of the stash ${name}:: (perl's own names in it are not all known)") }
    method NEXTKEY($last)      { return _refuse("the keys of the stash ${name}:: (perl's own names in it are not all known)") }

    # _refuse($why): a question the stash does not answer, stopped by name.
    sub _refuse ($why) {
        print STDERR "chalk: refused at run time: $why\n";
        exit 255;
    }

    method declare_field($field_name, %opts) {
        $self->_assert_unsealed('declare_field');
        my $field = Chalk::MOP::Field->new(
            name    => $field_name,
            class   => $self,
            fieldix => scalar(@fields),
            %opts,
        );
        push @fields, $field;
        return $field;
    }

    method declare_method($method_name, %opts) {
        $self->_assert_unsealed('declare_method');
        my $method = Chalk::MOP::Method->new(
            name  => $method_name,
            class => $self,
            %opts,
        );
        push @methods, $method;
        return $method;
    }

    method declare_sub($sub_name, %opts) {
        $self->_assert_unsealed('declare_sub');
        my $sub = Chalk::MOP::Sub->new(
            name  => $sub_name,
            class => $self,
            %opts,
        );
        push @subs, $sub;
        return $sub;
    }

    method declare_import($module, %opts) {
        $self->_assert_unsealed('declare_import');
        # Deduplicate: return existing import if the same module is already registered
        # WITH the same keyword. Earley parse ambiguity can cause semantic actions to
        # fire multiple times — but `use warnings;` and `no warnings '...';` are
        # DIFFERENT declarations on the same module and must both survive.
        my $kw = $opts{keyword} // 'use';
        for my $existing (@imports) {
            return $existing
                if $existing->module() eq $module
                && ($existing->keyword() // 'use') eq $kw;
        }
        my $import = Chalk::MOP::Import->new(
            module => $module,
            class  => $self,
            %opts,
        );
        push @imports, $import;
        return $import;
    }

    # is_feature_class: a class of the class feature (its `new` constructs),
    # told from a plain package.
    method is_feature_class() { return scalar(@fields) || scalar(@methods) || $is_class ? true : false }

    # construct_instance($visitor): perl's construction protocol, at compile
    # time, for every call of new at once (which params a call gives is known
    # only when it runs) -- the same as SoN::MOP::Class's. The class chain
    # from the root (:isa): every field of it set (initialize_fields), then
    # each class's ADJUST blocks; last, the check that no other param was
    # given. The visitor builds each step and says each refusal
    # (refuse($why), which does not return).
    # (docs/plans/2026-12-16-construction-protocol-in-the-mop.md)
    method construct_instance($visitor) {
        # (plain forms: the bootstrap's Perl target reads postfix `for`,
        # a bare `defined` and `$i++` as an argument wrongly)
        my @chain;
        my $k = $self;
        while ($k) {
            $visitor->refuse('an :isa of a package not of the class feature') unless $k->is_feature_class;
            $visitor->refuse('an :isa cycle') if @chain > 64;
            unshift @chain, $k;
            my $p = $k->parent_name;
            $k = defined $p && length $p ? $mop->for_class($p) // $visitor->refuse("an :isa of a class not here ($p)") : undef;
        }
        $visitor->init_fields($self);
        for my $cls (@chain) {
            my $i = 0;
            for my $blk ($cls->adjust_blocks) {
                $visitor->adjust($blk, $i);
                $i = $i + 1;
            }
        }
        $visitor->no_other_params;
        return;
    }

    # initialize_fields($visitor): perl's initfields, one a class: its
    # parent's fields set by the parent's own, then each of its fields by
    # fieldix.
    method initialize_fields($visitor) {
        my $p = $self->parent_name;
        if (defined $p && length $p) {
            $visitor->init_fields($mop->for_class($p) // $visitor->refuse("an :isa of a class not here ($p)"));
        }
        my @byix;
        for my $x (@fields) { $byix[ $x->fieldix ] = $x }
        for my $f (grep { defined($_) } @byix) {
            $visitor->refuse('a field default the producer does not model (' . $name . ' ' . $f->name . ')') if $f->default_unmodeled;
            my $param = defined $f->param_name;
            if    ($param && $f->has_default) { $visitor->field_param_or_init($f) }
            elsif ($param)                    { $visitor->field_param_or_die($f) }
            elsif ($f->has_default)           { $visitor->field_init($f) }
            else                              { $visitor->field_empty($f) }
        }
        return;
    }

    method declare_adjust(%opts) {
        $self->_assert_unsealed('declare_adjust');
        my $adjust = Chalk::MOP::Phaser::Adjust->new(
            class           => $self,
            source_position => scalar(@adjust_blocks),
            %opts,
        );
        push @adjust_blocks, $adjust;
        return $adjust;
    }

    # declare_class_scope_var($decl): a class-level `my`, in order. The
    # declaration is the parser's node, opaque here; its name's binding is the
    # parser's to keep (Chalk::Bootstrap::Perl::Actions::class_bindings).
    method declare_class_scope_var($vardecl_node) {
        $self->_assert_unsealed('declare_class_scope_var');
        push @class_scope_vars, $vardecl_node;
        return $vardecl_node;
    }

    # declare_statement($node): a statement run where the package is
    # compiled (`my $x = 3;`, `print ...;` outside any sub), in order. The
    # node is the parser's, opaque here.
    method declare_statement($node) {
        $self->_assert_unsealed('declare_statement');
        push @statements, $node;
        return $node;
    }

    method declare_use_constant($name, $value_node) {
        $self->_assert_unsealed('declare_use_constant');
        # $name is a plain string (the constant name, no sigil).
        # $value_node is a Chalk::IR::Node::Constant (or similar IR node).
        # Returns a plain hashref entity, NOT a Chalk::MOP::UseConstant class
        # (YAGNI per Phase 7c-prep design — promote to a typed class when
        # state accumulates beyond {name, value}).
        my $entry = { name => $name, value => $value_node };
        push @use_constants, $entry;
        return $entry;
    }

    method find_method($search_name) {
        for my $m (@methods) {
            return $m if $m->name eq $search_name;
        }
        if (defined $superclass) {
            return $superclass->find_method($search_name);
        }
        return;
    }

    # order() -> [ the names of the classes that perl looks in for its methods, itself first ]; an undef among them
    # stands for what a class of parents not known may have next.
    method order () { return $is_c3 ? $self->c3_order : $self->depth_first }
    method depth_first () {
        my @next = ($name);
        my ( %seen, @order );
        while ( defined( my $at = shift @next ) ) {
            next if $seen{$at}++;
            # ('' stands for what is not known, until the end)
            push @order, $at;
            my $class = length $at ? $mop->for_class($at) : undef;
            my $above = $class ? $class->parents : undef;
            $above //= length $at ? [''] : [];
            @next = ( $above->@*, @next );
        }
        return [ map { length $_ ? $_ : undef } @order ];
    }
    # c3_order() -> the same by C3, whatever its parents ask for. (perl dies of classes that have no such order)
    method c3_order () {
        return [ $name, undef ] if !defined $parents;
        my @ways;
        for my $above ( $parents->@* ) {
            my $class = $mop->for_class($above);
            my $order = $class ? $class->c3_order : [undef];
            return [ $name, undef ] if grep { !defined } $order->@*;
            push @ways, [ $order->@* ];
        }
        push @ways, [ $parents->@* ];
        my @order = ($name);
        while ( my @left = grep { scalar $_->@* } @ways ) {
            my %later;
            for my $way (@left) { $later{$_} = true for $way->@[ 1 .. $way->$#* ] }
            my ($first) = grep { !$later{$_} } map { $_->[0] } @left;
            return [ $name, undef ] if !defined $first;
            push @order, $first;
            for my $way (@left) { shift $way->@* if $way->[0] eq $first }
        }
        return \@order;
    }

    method ancestors() {
        my @chain;
        my $current = $superclass;
        while (defined $current) {
            push @chain, $current;
            $current = $current->superclass;
        }
        return @chain;
    }

    method all_nodes() {
        my @nodes;
        for my $owner (@methods, @subs) {
            next unless $owner->can('graph');
            my $g = $owner->graph;
            next unless defined $g;
            push @nodes, $g->nodes->@*;
        }
        return @nodes;
    }

    method resolve_adjust_blocks() {
        my @result;
        # Base-class-first order: ancestors in reverse, then self
        my @ancestor_chain = reverse $self->ancestors;
        for my $cls (@ancestor_chain) {
            push @result, $cls->adjust_blocks;
        }
        push @result, @adjust_blocks;
        return @result;
    }
}
