
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ROM_tb is
end entity ROM_tb;

architecture a_ROM_tb of ROM_tb is

    component ROM is
        port(
            address_ROM : in  unsigned(6 downto 0);
            instruction : out unsigned(15 downto 0);
            read_en     : in  std_logic
        );
    end component;

    constant period_time : time := 100 ns;

    signal endereco : unsigned(6 downto 0) := "0000000";
    signal dado     : unsigned(15 downto 0);
    signal read_en  : std_logic := '0';

begin

    uut: ROM
        port map(
            address_ROM => endereco,
            instruction => dado,
            read_en     => read_en
        );

    processo_enderecos: process
    begin
        -- Habilita a leitura da ROM
        read_en <= '1';

        -- Testa os endereços que contêm instruções
        endereco <= "0000000"; wait for period_time; -- Endereço 0: LD R0, 5
        endereco <= "0000001"; wait for period_time; -- Endereço 1: LD R1, 8
        endereco <= "0000010"; wait for period_time; -- Endereço 2: ADD R2, R0, R1
        endereco <= "0000011"; wait for period_time; -- Endereço 3: SUBI R2, R2, 1
        endereco <= "0000100"; wait for period_time; -- Endereço 4: LD R3, 15
        endereco <= "0000101"; wait for period_time; -- Endereço 5: LD R4, 7
        endereco <= "0000110"; wait for period_time; -- Endereço 6: ADDI R4, R4, 4
        endereco <= "0000111"; wait for period_time; -- Endereço 7: SUB R3, R4
        endereco <= "0001000"; wait for period_time; -- Endereço 8: JMP 12
        endereco <= "0001001"; wait for period_time; -- Endereço 9: NOP
        endereco <= "0001010"; wait for period_time; -- Endereço 10: NOP
        endereco <= "0001011"; wait for period_time; -- Endereço 11: NOP
        endereco <= "0001100"; wait for period_time; -- Endereço 12: MOV R0, R3

        -- Testa um endereço sem instrução definida explicitamente
        endereco <= "1111111"; wait for period_time; -- Endereço 127

        -- Testa a ROM desabilitada
        read_en <= '0';
        endereco <= "0000000";
        wait for period_time;

        -- Finaliza o processo de teste
        wait;
    end process processo_enderecos;

end architecture a_ROM_tb;