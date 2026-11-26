create table jogadores (
    id serial primary key,
    nickname varchar(50) unique not null,
    email varchar(100) unique not null,
    senha varchar(100) not null,
    status varchar(20) default 'ativo'
        check (status in ('ativo', 'inativo', 'banido')),
    data_cadastro timestamp default current_timestamp
);


create table modalidades (
    id serial primary key,
    nome_jogo varchar(100) unique not null,
    categoria varchar(50) not null
);


create table torneios (
    id serial primary key,
    modalidade_id int not null references modalidades(id),
    nome_torneio varchar(100) not null,
    data_inicio date not null,
    data_fim date not null,
    check (data_fim >= data_inicio)
);


create table inscricoes (
    id serial primary key,
    jogador_id int not null references jogadores(id),
    torneio_id int not null references torneios(id),
    data_inscricao timestamp default current_timestamp,
    status varchar(20) default 'confirmada'
        check (status in ('confirmada', 'pendente', 'cancelada')),
    unique (jogador_id, torneio_id)
);


create table partidas (
    id serial primary key,
    jogador_id int not null references jogadores(id),
    torneio_id int not null references torneios(id),
    titulo_partida varchar(100) not null,
    data_agendamento timestamp not null,
    status varchar(20) default 'agendada'
        check (status in ('agendada', 'em andamento', 'finalizada', 'cancelada')),
    data_criacao timestamp
);


create table historico_partidas (
    id serial primary key,
    partida_id int not null references partidas(id),
    acao varchar(50) not null,
    descricao varchar(200),
    data_registro timestamp default current_timestamp
);


insert into jogadores (nickname, email, senha, status)
values
('guilherme_gamer', 'guilherminho@email.com', '123456', 'ativo'),
('danielex', 'danimel@email.com', '654321', 'ativo'),
('freitas123', 'enzow@email.com', '987654', 'ativo'),
('muri hh', 'careca@email.com', '111222', 'inativo'),
('vitor_melao', 'vitinho@email.com', '333444', 'banido');


insert into modalidades (nome_jogo, categoria)
values
('fortnite', 'fps'),
('sky wars', 'minecraft'),
('counter strike 2', 'fps');


insert into torneios
(modalidade_id, nome_torneio, data_inicio, data_fim)
values
(1, 'copa fortnite', current_date + 1, current_date + 10),
(2, 'guerra no ceu', current_date + 5, current_date + 15),
(3, 'torneio cs2', current_date + 10, current_date + 20);


insert into inscricoes (jogador_id, torneio_id, status)
values
(1, 1, 'confirmada'),
(2, 2, 'confirmada'),
(3, 3, 'pendente');



create function fn_validar_partida()
returns trigger
language plpgsql
as $$
declare
 v_status varchar(20);
begin
select status
into v_status
from jogadores
where id = new.jogador_id;

    if v_status is null or v_status <> 'ativo' then
        raise exception 'jogador nao esta ativo!';
    end if;

    new.data_criacao = current_timestamp;

    return new;
end;
$$;


create trigger trg_validar_partida
before insert on partidas
for each row
execute function fn_validar_partida();


create function fn_registrar_historico()
returns trigger
language plpgsql
as $$
begin
    insert into historico_partidas
    (partida_id, acao, descricao)
    values
    (new.id, 'criacao', 'partida cadastrada no sistema');

    return new;
end;
$$;


create trigger trg_registrar_historico
after insert on partidas
for each row
execute function fn_registrar_historico();




insert into partidas
(jogador_id, torneio_id, titulo_partida, data_agendamento, status)
values
(1, 1, 'guilherme_gamer x player 2', current_timestamp + interval '3 days', 'agendada'),
(2, 2, 'danilex x player 4', current_timestamp + interval '7 days', 'agendada'),
(3, 3, 'freitas1123 x player 5', current_timestamp + interval '10 days', 'agendada');


create function fn_buscar_jogadores(p_termo varchar)
returns table (
    id int,
    nickname varchar(50),
    email varchar(100),
    status varchar(20)
)
language plpgsql
as $$
begin
    return query
    select
        j.id,
        j.nickname,
        j.email,
        j.status
    from jogadores j
    where j.nickname ilike '%' || p_termo || '%'
    or j.email ilike '%' || p_termo || '%';
end;
$$;



create view vw_painel_principal as
select
    jogadores.nickname,
    partidas.titulo_partida,
    modalidades.categoria,
    partidas.data_agendamento,
    partidas.status
from partidas
join jogadores
on partidas.jogador_id = jogadores.id
join torneios
on partidas.torneio_id = torneios.id
join modalidades
on torneios.modalidade_id = modalidades.id;



create view vw_cronograma_partidas as
select
    partidas.id,
    partidas.titulo_partida,
    partidas.data_agendamento,
    partidas.status,
    partidas.data_agendamento::date - current_date as dias_restantes,
    jogadores.nickname
from partidas
join jogadores
on partidas.jogador_id = jogadores.id
order by partidas.data_agendamento asc;




select * from jogadores;

select * from modalidades;

select * from torneios;

select * from inscricoes;

select * from partidas;

select * from historico_partidas;




select * from fn_buscar_jogadores('guilherme_gamer');




select * from vw_painel_principal;



select * from vw_cronograma_partidas
order by data_agendamento asc;
