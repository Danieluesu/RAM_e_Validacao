library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity processador_tb is
end entity;

architecture a_processador_tb of processador_tb is

    component processador is
        port(
            clk_geral     : in std_logic;
            rst_geral     : in std_logic;
            numero_primo  : out signed(31 downto 0)
        );
    end component;

    constant period_time : time := 100 ns;
    signal finished      : std_logic := '0';
    signal clk_s         : std_logic := '0';
    signal rst_s         : std_logic := '0';
    signal numero_primo_tb : signed(31 downto 0);

begin

    uut: processador port map(
        clk_geral     => clk_s,
        rst_geral     => rst_s,
        numero_primo  => numero_primo_tb
    );

    reset_global: process
    begin
        rst_s <= '1';
        wait for period_time * 2;

        rst_s <= '0';
        wait;
    end process reset_global;

    sim_time_proc: process
    begin
        wait for 120000 ns;
        finished <= '1';
        wait;
    end process sim_time_proc;

    clk_proc: process
    begin
        while finished /= '1' loop
            clk_s <= '0';
            wait for period_time / 2;
            clk_s <= '1';
            wait for period_time / 2;
        end loop;

        wait;
    end process clk_proc;

end architecture;