import { useEffect, useState } from 'react';
import PengineClient, { PrologTerm } from './PengineClient';
import Board from './Board';
import Block from './Block';
import { delay } from './util';

export type Grid = (number | "-")[];
interface EffectTerm extends PrologTerm {
  functor: "effect";
  args: [Grid, EffectInfoTerm[]];
}

type EffectInfoTerm = NewBlockTerm | PrologTerm;
interface NewBlockTerm extends PrologTerm {
  functor: "newBlock";
  args: [number];
}

function Game() {
  // State
  const [pengine, setPengine] = useState<any>(null);
  const [grid, setGrid] = useState<Grid | null>(null);
  const [numOfColumns, setNumOfColumns] = useState<number | null>(null);
  const [score, setScore] = useState<number>(0);
  const [shootBlock, setShootBlock] = useState<number | null>(null);
  const [waiting, setWaiting] = useState<boolean>(false);
  const [comboMessage, setComboMessage] = useState<string | null>(null);
  const [maxTotal, setMaxTotal] = useState<number>(0);
  const [blockMessage, setBlockMessage] = useState<string | null>(null);
  const [divide, setDivide] = useState<number>(0);

  useEffect(() => {
    // This is executed just once, after the first render.
    connectToPenginesServer();
  }, []);

  useEffect(() => {
    if (pengine) {
      // This is executed after pengine was set.
      initGame();
    }
  }, [pengine]);

  async function connectToPenginesServer() {
    setPengine(await PengineClient.create()); // Await until the server is initialized
  }

  async function initGame() {
    const queryS = 'init(Grid, NumOfColumns), randomBlock(Grid, Block)';
    const response = await pengine!.query(queryS);
    setGrid(response['Grid']);
    setShootBlock(response['Block']);
    setNumOfColumns(response['NumOfColumns']);
   
    // Inicializar maxTotal con el valor máximo en la grilla inicial
      setMaxTotal(512);
    }  

  /**
   * Called when the player clicks on a lane.
   */
  async function handleLaneClick(lane: number) {
    // No effect if waiting.
    if (waiting) {
      return;
    }
    /*
    Build Prolog query, which will be something like:
    shoot(2, 2, "[4,2,8,64,32,2,-,-,4,16,-,-,-,-,2,-,-,-,-,16,-,-,-,-,2,-,-,-,-,-,-,-,-,-,-]", 5, Effects), last(Effects, effect(RGrid,_)), randomBlock(RGrid, Block).
    */
    const gridS = JSON.stringify(grid).replace(/"/g, '');
    const queryS = `shoot(${shootBlock}, ${lane}, ${gridS}, ${numOfColumns}, Effects), last(Effects, effect(RGrid,_)), randomBlock(RGrid, Block)`;
    setWaiting(true);
    const response = await pengine.query(queryS);    
    
    if (response) {      
      // Reset combo counter at the beginning of a new shot
      animateEffect(response['Effects'], 0);
      setShootBlock(response['Block']);
    } else {
      setWaiting(false);
    }
  }
  
  
  
  /**
   * Displays each grid of the sequence as the current grid in 1sec intervals, and considers the other effect information.
   * @param effects The list of effects to be animated.
   * @param comboCount The current combo count for this shot sequence.
  */
 async function animateEffect(effects: EffectTerm[], comboCount: number = 0) {
   const effect = effects[0];    
   const [effectGrid, effectInfo] = effect.args;
   setGrid(effectGrid);
   
   let hasNewBlock = false;
   
   effectInfo.forEach((effectInfoItem) => {
     const { functor, args } = effectInfoItem;
     switch (functor) {
       case 'newBlock':
         setScore(score => score + args[0]);
         hasNewBlock = true;
         break;
         default:
           break;
          }
        });
        
        // If there was a newBlock effect, increment the combo counter
        if (hasNewBlock) {
          const newComboCount = comboCount + 1;
          setComboMessage(`Combo x${newComboCount}`);
          
          // Hide the message after 2 seconds
          setTimeout(() => {
            setComboMessage(null);
          }, 2000);
          
          // Update comboCount for the next animation
          comboCount = newComboCount;
        }
        
        const restRGrids = effects.slice(1);
        if (restRGrids.length === 0) {
          setWaiting(false);
          checkMaxBlockUpdates(effects);
          return;
        }
        await delay(1000);
        animateEffect(restRGrids, comboCount);
      }
      
      if (grid === null) {
        return null;
      }
      function checkMaxBlockUpdates(effects: EffectTerm[]) {
      for (const effect of effects) {
        const [, effectInfo] = effect.args;
    
        for (const item of effectInfo) {
          if (item.functor === 'newBlock') {
            const newBlockValue = item.args[0];
    
            // Ignorar si no es nuevo o si es 8192
            if (newBlockValue > maxTotal && newBlockValue !== 8192) {
              setMaxTotal(newBlockValue);
    
              if (newBlockValue > 512) {
                // Desbloqueo: / 8 (2^3) si max < 16384, / 16 (2^4) si  max >= 16384
                const unlockDivisor = newBlockValue < 16384 ? Math.pow(2, 3) : Math.pow(2, 4);
                const unlocked = newBlockValue / unlockDivisor;
    
                setBlockMessage(`New Block Added: ${unlocked}`);
                setTimeout(() => setBlockMessage(null), 2500);
    
                // Eliminado: / 512 (2^9) si < 16384, / 1024 (2^10) si >= 16384
                const removedDivisor = newBlockValue < 16384 ? Math.pow(2, 9) : Math.pow(2, 10);
                const removed = newBlockValue / removedDivisor;
    
                if (removed >= 2) {
                  setTimeout(() => {
                    setBlockMessage(`Eliminated Block: ${removed}`);
                    setTimeout(() => setBlockMessage(null), 2500);
                  }, 3000);
                }
              }
            }
          }
        }
      }
    }
      
      return (
        <div className="game">
      <div className="header">
        <div className="score">{score}</div>
        {comboMessage && (
          <div className="combo-message">{comboMessage}</div>
        )}
        {blockMessage && (
          <div className="block-message">{blockMessage}</div>
        )}
      </div>
      <Board
        grid={grid}
        numOfColumns={numOfColumns!}
        onLaneClick={handleLaneClick}
      />
      <div className='footer'>
        <div className='blockShoot'>
          <Block value={shootBlock!} position={[0, 0]} />
        </div>
      </div>
    </div>
  );
}

export default Game;