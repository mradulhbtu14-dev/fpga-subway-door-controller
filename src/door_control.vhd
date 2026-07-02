
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity door_control is

  Port ( 
  
             clk,reset : in std_logic;
             obst,done : in std_logic;
             timer_clr : out std_logic;
      s_blink, r_blink : out std_logic;
   timer_sel, disp_sel : out std_logic_vector (1 downto 0)
    
  );

end door_control;

architecture door_arch of door_control is

type state_type is (closed, closing, openn, opening);
signal state_reg, state_next : state_type;

begin

process (clk, reset)
                                 --state register
begin

  if (reset = '1') then
  
      state_reg <= closed;
      
elsif (clk'event and clk = '1') then

      state_reg <= state_next;
      
  end if;
  
 end process;
 
--next state output logic
                                                          
process(state_reg,obst,done)

 begin
 
  state_next <= state_reg;
     s_blink <= '0';   
     r_blink <= '0';
   timer_clr <= '0';    --we start the timer_clr at zero
    disp_sel <= "00";   --default display is closed
     
 case state_reg is
 
when closed =>

                   disp_sel <= "00";     --CLOSED
                  timer_sel <= "00";    --5 sec
                  
                     if done = '1' then  --door starts to open
              
                 state_next <= opening;  --state change
                  timer_clr <= '1';      --whenever we change state the timer is reset to zero
                     end if;
             
when opening =>

                    disp_sel <= "01";    --OPENING
                     s_blink <= '1';     --slow blinking starts
                   timer_sel <= "01";    --4 sec times starts

                    if done = '1' then
              
                state_next <= openn;
                 timer_clr <= '1';
 
                    end if;
              
when openn =>

                   s_blink <= '1';       --slow blinking starts                
                   r_blink <= '1';       --fast blinking
                 timer_sel <= "10";      --11 sec timer starts
                  disp_sel <= "10";      --OPEN
                  
                    if done = '1' then
              
                state_next <= closing;
                 timer_clr <= '1';
 
                    end if;
                  
                  
 when closing =>
 
                   r_blink <= '1';       --fast blinking
                 timer_sel <= "11";      --4 sec timer
                  disp_sel <= "11";      --CLOSING
                   
                   if obst = '1' then
                   
               state_next <= opening;
                timer_clr <= '1';                   
                                    
                elsif done = '1' then
              
               state_next <= closed;
                timer_clr <= '1';
 
             end if;
                 
            end case;
                 
           end process;
 
         end door_arch;
