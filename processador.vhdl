library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity processador is
    port (  
        clk_geral      : in  std_logic;
        rst_geral      : in  std_logic
    );
end entity;

architecture a_processador of processador is

    component BANCO_ULA is
        port(
            clk_BU       : in  std_logic;
            rst_BU       : in  std_logic;
            cte          : in  signed(31 downto 0);
            seletor_cte  : in  std_logic; -- LD
            seletor_1_BU : in  std_logic;
            seletor_2_BU : in  std_logic;
            Z_BU         : out std_logic;
            OV_BU        : out std_logic;
            N_BU         : out std_logic;
            wr_en_BU     : in  std_logic;
            r1_BU        : in  unsigned(2 downto 0);
            r2_BU        : in  unsigned(2 downto 0);
            wr_BU        : in  unsigned(2 downto 0)
        );
    end component;
    
    component UC_PC_ROM is
        port(
            clk_UC_PC_ROM  : in  std_logic;
            rst_UC_PC_ROM  : in  std_logic;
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
            N              : in  std_logic  -- flag de negativo
        );
    end component;
    
    signal connection_cte         : signed(31 downto 0);
    signal connection_seletor_cte : std_logic;
    signal connection_seletor_1   : std_logic;
    signal connection_seletor_2   : std_logic;
    signal connection_wr_en       : std_logic;
    signal connection_r1          : unsigned(2 downto 0);
    signal connection_r2          : unsigned(2 downto 0);
    signal connection_wr          : unsigned(2 downto 0);
    signal connection_Z           : std_logic;
    signal connection_OV          : std_logic;
    signal connection_N           : std_logic;

begin
    inst_BANCO_ULA : BANCO_ULA port map(
                               clk_BU       => clk_geral,
                               rst_BU       => rst_geral,
                               cte          => connection_cte,
                               seletor_cte  => connection_seletor_cte,
                               seletor_1_BU => connection_seletor_1,
                               seletor_2_BU => connection_seletor_2,
                               Z_BU         => connection_Z,
                               OV_BU        => connection_OV,
                               N_BU         => connection_N,
                               wr_en_BU     => connection_wr_en,
                               r1_BU        => connection_r1,
                               r2_BU        => connection_r2,
                               wr_BU        => connection_wr
    );

    inst_UC_PC_ROM : UC_PC_ROM port map(
                               clk_UC_PC_ROM => clk_geral,
                               rst_UC_PC_ROM => rst_geral,
                               cte_inst_UC => connection_cte,
                               seletor_cte_UC => connection_seletor_cte,
                               seletor_1_UC => connection_seletor_1,
                               seletor_2_UC => connection_seletor_2,
                               wr_en_banco => connection_wr_en,
                               r1_instr_UC => connection_r1,
                               r2_instr_UC => connection_r2,
                               wr_instr_UC => connection_wr,
                               Z => connection_Z,
                               OV => connection_OV,
                               N => connection_N
    );
           
end architecture;