// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import com.fairygui.GComponent;
   import com.fairygui.GTree;
   import mmo.loader.CompactDomain;
   
   public class AQGSubPanelStrategy extends DialogStrategy
   {
      
      protected var _impl:AQGSubPanelStrategyBase;
      
      protected var _constructorArgs:Array;
      
      public function AQGSubPanelStrategy(param1:Array, param2:CompactDomain = null, param3:Object = null)
      {
         super();
         this._constructorArgs = [param1,param2,param3];
      }
      
      override public function init(param1:*) : void
      {
         super.init(param1);
         var _loc2_:* = (res as GComponent).getChild("__tab");
         if(_loc2_ is GTree)
         {
            this._impl = new AQGSubPanelStrategyTree(this._constructorArgs[0],this._constructorArgs[1],this._constructorArgs[2]);
         }
         else
         {
            this._impl = new AQGSubPanelStrategyList(this._constructorArgs[0],this._constructorArgs[1],this._constructorArgs[2]);
         }
         this._impl.init(param1);
      }
      
      public function invalidateData() : void
      {
         if(Boolean(this._impl))
         {
            this._impl.invalidateData();
         }
      }
      
      public function changePageByKey(param1:Number) : Boolean
      {
         if(Boolean(this._impl))
         {
            return this._impl.selectTabByKey(param1);
         }
         return false;
      }
      
      public function getSelectConfigIndex() : Number
      {
         return this._impl.getSelectConfigIndex();
      }
      
      override public function dispose() : void
      {
         if(Boolean(this._impl))
         {
            this._impl.dispose();
            this._impl = null;
         }
         super.dispose();
      }
   }
}

