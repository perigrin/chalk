# ABOUTME: Chalk::Target::LLVM::Node's op classes, one per LLVM op, each printing its own
# ABOUTME: line of .ll (to_ll): variables kept in memory, scalar references and package variables by their global.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::Target::LLVM::Node::Alloca :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my $nm = $self->name;
        # (with a header, as a cell's: a reference to one is told from it by nothing)
        return "$nm.s = alloca %HScalar  ; my " . $self->attr->{name}
            . "\n  store %HScalar { i64 " . Chalk::Target::LLVM::Runtime::header(6) . ", %Scalar zeroinitializer }, %HScalar* $nm.s"
            . "\n  $nm = getelementptr %HScalar, %HScalar* $nm.s, i32 0, i32 1, i32 0";
    }
}
# ONE COUNT MORE, OR ONE LESS, of a value (Ownership places them): the last one less frees it.
class Chalk::Target::LLVM::Node::Dup :isa(Chalk::Target::LLVM::Node) {
    our %OF = ( '%Slot' => '', '%Str' => '_str', '%Array*' => '_array', '%Slot*' => '_cell', '%Slot**' => '_env' );
    method to_ll () { $self->_void( '@t2_dup' . $OF{ $self->inputs->[0]->type } ) }
}
class Chalk::Target::LLVM::Node::Drop :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->_void( '@t2_drop' . $Chalk::Target::LLVM::Node::Dup::OF{ $self->inputs->[0]->type } ) }
}
# A VARIABLE ON THE STACK, at a way out of its function: undef again.
class Chalk::Target::LLVM::Node::CellEnd :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { 'call void @t2_cell_give(%Slot* ' . $self->inputs->[0]->name . ', %Slot zeroinitializer)' }
}
# A SCOPE'S HOLD ON A VALUE ENDS (T1's ScopeDrop): nothing is done here, but the
# value is read, so it lives till here, and goes here if this is its last use.
class Chalk::Target::LLVM::Node::ScopeEnd :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { '; the end of ' . $self->inputs->[0]->name }
}
# What a sub's last statement made goes as its caller's statement ends.
class Chalk::Target::LLVM::Node::HandOn :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_hand_on') } }
class Chalk::Target::LLVM::Node::HandedMark :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->name . ' = call i64 @t2_handed_n()' } }
class Chalk::Target::LLVM::Node::HandedEnd :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_void('@t2_handed_end') } }
class Chalk::Target::LLVM::Node::DestroysOn :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { 'call void @t2_destroys_on(i1 ' . ( $self->attr->{warns} ? 1 : 0 ) . ')' }
}
# A LITERAL'S READ-ONLY CELL (t2_ro_pool's): one per site, a store through it dies.
class Chalk::Target::LLVM::Node::ROCell :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = getelementptr [256 x %HScalar], [256 x %HScalar]* @t2_ro_pool, i64 0, i64 ' . $self->attr->{index} . ', i32 1, i32 0' }
}
# A `my` made anew each pass: a new cell where the pass reaches it.
class Chalk::Target::LLVM::Node::NewCell :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot* @t2_cell_new()  ; my ' . $self->attr->{name} . ', this pass' }
}
class Chalk::Target::LLVM::Node::HeapCell :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot* @t2_cell_new()  ; my ' . $self->attr->{name} . ', captured' }
}
class Chalk::Target::LLVM::Node::Load :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = load %Slot, %Slot* ' . $self->inputs->[0]->name }
}
class Chalk::Target::LLVM::Node::Store :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { my @in = $self->inputs->@*; 'call void @t2_cell_set(%Slot* ' . $in[1]->name . ', %Slot ' . $in[0]->name . ')' }
}
# A scalar deref of a string: its message and package as constants.
class Chalk::Target::LLVM::Node::SDeref :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my %a = $self->attr->%*;
        my $at = $self->_cstr($a{msg}, $a{id}) . ', ' . $self->_cstr($a{pk}, $a{pkid});
        return $self->name . ' = call %Slot @t2_sderef(' . $self->_args($self->inputs->@*) . ", i1 $a{strict}, $at)";
    }
}
class Chalk::Target::LLVM::Node::SDerefAlias :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my %a = $self->attr->%*;
        my $at = $self->_cstr($a{msg}, $a{id}) . ', ' . $self->_cstr($a{pk}, $a{pkid});
        return $self->name . ' = call %Slot @t2_sderef_alias(' . $self->_args($self->inputs->@*) . ", i1 $a{strict}, $at)";
    }
}
class Chalk::Target::LLVM::Node::SStore :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my %a = $self->attr->%*;
        my $at = $self->_cstr($a{msg}, $a{id}) . ', ' . $self->_cstr($a{pk}, $a{pkid});
        return 'call void @t2_sstore(' . $self->_args($self->inputs->@*) . ", i1 $a{strict}, $at)";
    }
}
class Chalk::Target::LLVM::Node::SRef :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot @t2_sref(%Slot* ' . $self->inputs->[0]->name . ')' }
}
# An LVALUE reference (`\\substr(...)`): t2_lvref of the variable's cell, offset, length.
class Chalk::Target::LLVM::Node::LvRef :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { my @in = $self->inputs->@*; $self->name . ' = call %Slot @t2_lvref(%Slot* ' . $in[0]->name . ', %Slot ' . $in[1]->name . ', %Slot ' . $in[2]->name . ')' }
}
class Chalk::Target::LLVM::Node::SCell :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { my ($nm, $p) = ($self->name, $self->inputs->[0]->name); "$nm.p = extractvalue %Slot $p, 1\n  $nm = inttoptr i64 $nm.p to %Slot*" }
}
# The scalar an alias of a list's item names, for a closure's cell (t2_elem_cell).
class Chalk::Target::LLVM::Node::ElemCell :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot* @t2_elem_cell(%Slot ' . $self->inputs->[0]->name . ', i1 ' . ( $self->attr->{written} ? 'true' : 'false' ) . ')' }
}
# A package variable, by its global.
class Chalk::Target::LLVM::Node::GLoad :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = load %Slot, %Slot* ' . $self->attr->{global} }
}
class Chalk::Target::LLVM::Node::GHash :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot @t2_ghash(%Slot* ' . $self->attr->{global} . ')' }
}
class Chalk::Target::LLVM::Node::GArray :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Array* @t2_garray(%Slot* ' . $self->attr->{global} . ')' }
}
class Chalk::Target::LLVM::Node::GAddr :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = getelementptr %Slot, %Slot* ' . $self->attr->{global} . ', i64 0' }
}
# The scalar a package name is bound to now (t2_bind_addr): its global, or
# the new scalar a `local` bound it to.
class Chalk::Target::LLVM::Node::BindAddr :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { my @in = $self->inputs->@*; $self->name . ' = call %Slot* @t2_bind_addr(%Slot ' . $in[0]->name . ', %Slot* ' . $in[1]->name . ')' }
}
class Chalk::Target::LLVM::Node::GStore :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { 'call void @t2_cell_set(%Slot* ' . $self->attr->{global} . ', %Slot ' . $self->inputs->[0]->name . ')' }
}
# A SCALAR CONTAINER read and written through its metaobject (t2_mop_load,
# t2_mop_store): its cell, and for a store the value.
class Chalk::Target::LLVM::Node::MopLoad :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot @t2_mop_load(%Slot* ' . $self->inputs->[0]->name . ')' }
}
class Chalk::Target::LLVM::Node::MopStore :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { my @in = $self->inputs->@*; 'call void @t2_mop_store(%Slot* ' . $in[0]->name . ', %Slot ' . $in[1]->name . ')' }
}
# A SCALAR'S METAOBJECT MADE AN OBJECT's ($$, $/): its reads FETCH, its writes STORE.
class Chalk::Target::LLVM::Node::ObjScalarBind :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { my @in = $self->inputs->@*; 'call void @t2_objscalar_bind(%Slot* ' . $in[0]->name . ', %Slot ' . $in[1]->name . ')' }
}
class Chalk::Target::LLVM::Node::KindOfRef :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_kind_of_ref') } }

1;
