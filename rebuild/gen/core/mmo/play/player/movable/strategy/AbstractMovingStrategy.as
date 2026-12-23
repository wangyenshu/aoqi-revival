// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import mmo.play.player.movable.IMovable;
   
   public class AbstractMovingStrategy implements IMovingStrategy
   {
      
      protected var _controlItem:IMovable;
      
      public function AbstractMovingStrategy()
      {
         super();
      }
      
      public function setControlItem(param1:IMovable) : void
      {
         this._controlItem = param1;
      }
      
      public function dispose() : void
      {
         if(this._controlItem != null)
         {
            this._controlItem = null;
         }
      }
   }
}

