// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt.wrapper
{
   import com.fairygui.GComponent;
   import flash.display.DisplayObjectContainer;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.play.globalfunctions.isTypeOf;
   
   public class DOWrapper
   {
      
      private var _pool:Vector.<DOWrapperElement> = new Vector.<DOWrapperElement>();
      
      internal const packF:SetResPacker = new SetResPacker(null);
      
      internal const packG:SetGResPacker = new SetGResPacker(null);
      
      public function DOWrapper()
      {
         super();
         this.packF.enabledThrowError = true;
         this.packG.enabledSkipSelection = true;
      }
      
      public function wrapEmpty() : DOWrapperElement
      {
         return this.wrap(null);
      }
      
      public function wrap(param1:*) : DOWrapperElement
      {
         if(this._pool.length > 0)
         {
            return this._pool.shift().bind(param1);
         }
         return DOWrapperElement.newInstance(param1,this);
      }
      
      public function getPack(param1:*) : ISetResPacker
      {
         if(param1 === null || param1 === undefined)
         {
            throw new Error("The ref can not be null.");
         }
         if(isTypeOf(param1,GComponent))
         {
            return this.packG;
         }
         if(isTypeOf(param1,DisplayObjectContainer))
         {
            return this.packF;
         }
         throw new Error("Invalid ref type.");
      }
      
      internal function remove(param1:DOWrapperElement) : void
      {
         this._pool.push(param1);
      }
   }
}

