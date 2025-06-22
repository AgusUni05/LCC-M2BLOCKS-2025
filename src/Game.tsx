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

export interface HintResult {
  maxBlock: number | null;
  comboCount: number;
}

function Game() {
  const [pengine, setPengine] = useState<any>(null);
  const [grid, setGrid] = useState<Grid | null>(null);
  const [numOfColumns, setNumOfColumns] = useState<number | null>(null);
  const [score, setScore] = useState<number>(0);
  const [shootBlock, setShootBlock] = useState<number | null>(null);
  const [nextBlock, setNextBlock] = useState<number | null>(null);
  const [showNextBlock, setShowNextBlock] = useState<boolean>(false);
  const [waiting, setWaiting] = useState<boolean>(false);
  const [comboMessage, setComboMessage] = useState<string | null>(null);
  const [maxTotal, setMaxTotal] = useState<number>(0);
  const [blockMessage, setBlockMessage] = useState<string | null>(null);
  const [showHints, setShowHints] = useState<boolean>(false);
  const [hintResults, setHintResults] = useState<HintResult[]>([]);
  const [calculatingHints, setCalculatingHints] = useState<boolean>(false);
  const [comboMessageTimer, setComboMessageTimer] = useState<number | null>(null);
  const [gameOver, setGameOver] = useState<boolean>(false);

  useEffect(() => {
    connectToPenginesServer();
  }, []);

  useEffect(() => {
    if (pengine) {
      initGame();
    }
  }, [pengine]);

  // Añade este useEffect para limpiar los timers
  useEffect(() => {
    return () => {
      if (comboMessageTimer) {
        clearTimeout(comboMessageTimer);
      }
    };
  }, [comboMessageTimer]);

  async function connectToPenginesServer() {
    setPengine(await PengineClient.create());
  }

  async function initGame() {
    const queryS = 'init(Grid, NumOfColumns), randomBlock(Grid, Block), randomBlock(Grid, NextBlock)';
    const response = await pengine!.query(queryS);
    setGrid(response['Grid']);
    setShootBlock(response['Block']);
    setNextBlock(response['NextBlock']);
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
    
    //esconde la pista cuando se dispara un bloque
    setShowHints(false);
    
    const response = await pengine.query(queryS);    
    if (response) {    
    //resetea el contador de combos en un nuevo disparo  
      animateEffect(response['Effects'], 0);
      setShootBlock(nextBlock);
      setNextBlock(response['Block']);
      setShowNextBlock(false);
      
      
    } else {
      setWaiting(false);
    }
  }
  
  function handleNextBlockBooster() {
    setShowNextBlock(true);
    setTimeout(() => {
      setShowNextBlock(false);
    }, 5000);
  }


  async function handleHintBooster() {
    if (calculatingHints || !grid || !numOfColumns || !shootBlock || waiting) {
      return;
    }

    setCalculatingHints(true);
    const results: HintResult[] = [];
    
    
    for (let lane = 1; lane <= numOfColumns; lane++) {
      const result = await calculateLaneHint(lane);
      results.push(result);
    }
    
    setHintResults(results);
    setShowHints(true);
    setCalculatingHints(false);
    
    
    setTimeout(() => {
      setShowHints(false);
    }, 7000);
  }
  
  
  async function calculateLaneHint(lane: number): Promise<HintResult> {
    if (!grid || !shootBlock) {
      return { maxBlock: null, comboCount: 0 };
    }
    
    const gridS = JSON.stringify(grid).replace(/"/g, '');
    const queryS = `shoot(${shootBlock}, ${lane}, ${gridS}, ${numOfColumns}, Effects)`;
    
    try {
      const response = await pengine.query(queryS);
      
      if (response) {
        const effects = response['Effects'];
        let maxBlock = null;
        let comboCount = 0;
        
       
        for (const effect of effects) {
          const effectInfo = effect.args[1];
          
          for (const item of effectInfo) {
            if (item.functor === 'newBlock') {
              const blockValue = item.args[0];
              
              if (maxBlock === null || blockValue > maxBlock) {
                maxBlock = blockValue;
              }
              
              comboCount++;
            }
          }
        }
        
        return { maxBlock, comboCount };
      }
    } catch (error) {
      console.error(`Error calculating hint for lane ${lane}:`, error);
    }
    
    return { maxBlock: null, comboCount: 0 };
  }

  
  async function animateEffect(effects: EffectTerm[], comboCount: number = 0) {
    const effect = effects[0];    
    const [effectGrid, effectInfo] = effect.args;
    setGrid(effectGrid); // Esta actualización es asíncrona
    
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
        
    //si hay un efecto de nuevo bloque incrementa el contador de combos
    if (hasNewBlock) {
      const newComboCount = comboCount + 1;
       // Limpia el timer anterior si existe
      if (comboMessageTimer) {
        clearTimeout(comboMessageTimer);
      }
      
      setComboMessage(`Combo x${newComboCount}`);
      
      // Guarda la referencia al nuevo timer
      const timerId = window.setTimeout(() => {
        setComboMessage(null);
        setComboMessageTimer(null);
      }, 2500);
      
      setComboMessageTimer(timerId as unknown as number);
      
       //actualiza el contador de combos para la siguiente animación
     comboCount = newComboCount;
    }
    
    const restRGrids = effects.slice(1);
    if (restRGrids.length === 0) {
      setWaiting(false);
      checkMaxBlockUpdates(effects);
      
      // Verificar usando effectGrid directamente luego del efecto si la grilla ya esta llena y no se puede seguir jugando
      const hasEmptySpace = effectGrid.some(cell => cell === "-");
      if (!hasEmptySpace) {
        setGameOver(true);
      }
      return;
    }
    await delay(700);
    animateEffect(restRGrids, comboCount);
 }
      
 if (grid === null) {
   return null;
 }

 function checkMaxBlockUpdates(effects: EffectTerm[]) {
  let localMax = maxTotal;

  for (const effect of effects) {
    const [, effectInfo] = effect.args;

    for (const item of effectInfo) {
      if (item.functor === 'newBlock') {
        const newBlockValue = item.args[0];
        //Mensaje de nuevo bloque máximo (modularizado para mantener la lógica clara),  repite control de chequeo de bloques maximos
        if (newBlockValue > localMax && newBlockValue > 512){
          setBlockMessage(`New Max Block: ${newBlockValue}!`);
          setTimeout(() => setBlockMessage(null), 1500);
        }

        //si el nuevo bloque maximo es 8192 no se actualiza el maximo de la grilla ni se elimina un bloque (basado en la grilla dada por al catedra)
        if (newBlockValue > localMax && newBlockValue !== 8192) {
          localMax = newBlockValue;
          setMaxTotal(newBlockValue);

          if (newBlockValue > 512) {
            setTimeout(() => {
              const unlockDivisor = newBlockValue < 16384 ? Math.pow(2, 3) : Math.pow(2, 4);
              const unlocked = newBlockValue / unlockDivisor;

              setBlockMessage(`New Block Added: ${unlocked}`);
              setTimeout(() => setBlockMessage(null), 1500);
              
              // Tercer mensaje: Bloque eliminado del rango
              const removedDivisor = newBlockValue < 16384 ? Math.pow(2, 9) : Math.pow(2, 10);
              const removed = newBlockValue / removedDivisor;

              if (removed >= 2) {
                setTimeout(() => {
                  setBlockMessage(`Eliminated Block: ${removed}`);
                  setTimeout(() => setBlockMessage(null), 2500);
                }, 3000);
              }
            }, 3000);
          }
        }
      }
    }
  }
 }

 
 function restartGame() {
  setGameOver(false);
  setScore(0);
  setWaiting(true); // Prevenir interacciones durante el inicio
  setComboMessage(null);
  setBlockMessage(null);
  setShowHints(false);
  setHintResults([]);
  setMaxTotal(512); // Restablecer el valor máximo
  
  // Reinicia el juego
  initGame().then(() => {
    setWaiting(false);
  });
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
     <div className="board-container">
       {showHints && (
         <div className="hint-overlays">
           {Array.from({ length: numOfColumns! }).map((_, i) => (
             <div key={i} className="lane-hint-overlay">
               {hintResults[i] && (
                 <div className="hint-content">
                   {hintResults[i].maxBlock && (
                     <div className="hint-block">Block {hintResults[i].maxBlock}</div>
                   )}
                   {hintResults[i].comboCount > 0 && (
                     <div className="hint-combo">Combo x{hintResults[i].comboCount}</div>
                   )}
                   {!hintResults[i].maxBlock && hintResults[i].comboCount === 0 && (
                     <div className="hint-none">Sin efectos</div>
                   )}
                 </div>
               )}
             </div>
           ))}
         </div>
       )}
       <Board
         grid={grid}
         numOfColumns={numOfColumns!}
         onLaneClick={handleLaneClick}
       />
     </div>
     <div className='footer'>
       <div className='blockShoot-container'>
         <div className='blockShoot'>
           <Block value={shootBlock!} position={[0, 0]} />
         </div>
         {showNextBlock && (
           <div className='next-block'>
             <Block value={nextBlock!} position={[0, 0]} />
           </div>
         )}
       </div>
       <div className="boosters">
          <button 
            className="next-block-booster" 
            onClick={handleNextBlockBooster}
            disabled={showNextBlock || waiting}
          >
           Siguiente
          </button>
          <button 
            className="hint-booster" 
            onClick={handleHintBooster}
            disabled={showHints || waiting || calculatingHints}
          >
           {calculatingHints ? 'Calculando...' : 'Pista'}
          </button>
        </div>
     </div>
     {/* Modal de fin de juego */}
    {gameOver && (
      <div className="game-over-overlay">
        <div className="game-over-modal">
          <h2>¡Juego Terminado!</h2>
          <p>La grilla está llena. Tu puntuación final: {score}</p>
          <button 
            className="restart-button"
            onClick={restartGame}
          >
            Jugar de nuevo
          </button>
        </div>
      </div>
    )}
   </div>
 );
}

export default Game;