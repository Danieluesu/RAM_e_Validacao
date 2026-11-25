library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity processador is
    port (  
        clk_geral    : in  std_logic;
        rst_geral    : in  std_logic;
        numero_primo : out signed(31 downto 0)
    );
end entity;

architecture a_processador of processador is

    component BANCO_ULA_RAM is
        port(
            clk           : in  std_logic;
            rst           : in  std_logic;
            wr_en_banco   : in  std_logic;
            wr_en_RAM     : in  std_logic;
            cte           : in  signed(31 downto 0); -- constante a
            seletor_banco : in  std_logic;
            seletor_cte   : in  std_logic; -- seletor que define se a ULA vai receber uma constante
            seletor_1     : in  std_logic;
            seletor_2     : in  std_logic;
            Z             : out std_logic;
            OV            : out std_logic;
            N             : out std_logic;
            r1            : in  unsigned(2 downto 0);
            r2            : in  unsigned(2 downto 0);
            wr            : in  unsigned(2 downto 0);
            seletor_RAM   : in  std_logic; -- seletor que define se a ULA vai enviar o resultado para a RAM
            numero_primo  : out signed(31 downto 0)
        );
    end component;
    
    component UC_PC_ROM is
        port(
            clk_UC_PC_ROM  : in std_logic;
            rst_UC_PC_ROM  : in std_logic;
            ram_wr_en      : out std_logic;
            address_out    : out unsigned(6 downto 0);
            wr_en_banco    : out std_logic;
            seletor_1_UC   : out std_logic;
            seletor_2_UC   : out std_logic;
            seletor_cte_UC : out std_logic;
            cte_inst_UC    : out signed(31 downto 0); 
            r1_instr_UC    : out unsigned(2 downto 0);
            r2_instr_UC    : out unsigned(2 downto 0);
            wr_instr_UC    : out unsigned(2 downto 0);
            Z              : in  std_logic; -- flag de zero
            OV             : in  std_logic; -- flag de overflow
            N              : in  std_logic;  -- flag de negativo
            seletor_banco  : out std_logic; -- seletor que define se a ULA vai receber o valor do banco de registradores
            seletor_RAM    : out std_logic -- seletor que define se a ULA vai enviar o resultado para a RAM
        );
    end component;
    
    signal aux_cte           : signed(31 downto 0);
    signal aux_seletor_cte   : std_logic;
    signal aux_seletor_1     : std_logic;
    signal aux_seletor_2     : std_logic;
    signal aux_wr_en_banco   : std_logic;
    signal aux_r1            : unsigned(2 downto 0);
    signal aux_r2            : unsigned(2 downto 0);
    signal aux_wr            : unsigned(2 downto 0);
    signal aux_Z             : std_logic;
    signal aux_OV            : std_logic;
    signal aux_N             : std_logic;
    signal aux_seletor_banco : std_logic;
    signal aux_wr_en_RAM     : std_logic;
    signal aux_seletor_RAM   : std_logic;

begin

    inst_BANCO_ULA : BANCO_ULA_RAM port map(
                                           clk           => clk_geral,
                                           rst           => rst_geral,
                                           cte           => aux_cte,
                                           seletor_cte   => aux_seletor_cte,
                                           seletor_1     => aux_seletor_1,
                                           seletor_2     => aux_seletor_2,
                                           Z             => aux_Z,
                                           OV            => aux_OV,
                                           N             => aux_N,
                                           wr_en_banco   => aux_wr_en_banco,
                                           r1            => aux_r1,
                                           r2            => aux_r2,
                                           wr            => aux_wr,
                                           seletor_banco => aux_seletor_banco,
                                           wr_en_RAM     => aux_wr_en_RAM,
                                           seletor_RAM   => aux_seletor_RAM,
                                           numero_primo  => numero_primo
                                   );

    inst_UC_PC_ROM : UC_PC_ROM port map(
                                       clk_UC_PC_ROM  => clk_geral,
                                       rst_UC_PC_ROM  => rst_geral,
                                       cte_inst_UC    => aux_cte,
                                       seletor_cte_UC => aux_seletor_cte,
                                       seletor_1_UC   => aux_seletor_1,
                                       seletor_2_UC   => aux_seletor_2,
                                       wr_en_banco    => aux_wr_en_banco,
                                       r1_instr_UC    => aux_r1,
                                       r2_instr_UC    => aux_r2,
                                       wr_instr_UC    => aux_wr,
                                       Z              => aux_Z,
                                       OV             => aux_OV,
                                       N              => aux_N,
                                       ram_wr_en      => aux_wr_en_RAM,
                                       seletor_banco  => aux_seletor_banco,
                                       seletor_RAM    => aux_seletor_RAM
                               );

end architecture;