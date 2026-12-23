// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.DisplayObjectContainer;
   import flash.utils.getQualifiedClassName;
   
   public class DisplayObjectContainerEmulator extends InteractiveObjectEmulator
   {
      
      public function DisplayObjectContainerEmulator(param1:*)
      {
         super(param1);
         if(param1 is DisplayObjectContainer || param1 is GComponent)
         {
            return;
         }
         throw new Error("nonsupport type " + getQualifiedClassName(param1) + " only support DisplayObjectContainer and GObject");
      }
      
      public function get numChildren() : int
      {
         return this._source.numChildren;
      }
      
      public function addChild(param1:*) : *
      {
         var _loc2_:String = param1.name;
         if(this.isGObject)
         {
            if(param1 is DisplayObjectContainer)
            {
               param1 = new GObject(param1);
               param1.name = _loc2_;
            }
         }
         else if(param1 is GObject)
         {
            param1 = param1.displayObject;
            param1.name = _loc2_;
         }
         return this._source.addChild(param1);
      }
      
      public function addChildAt(param1:*, param2:int) : *
      {
         var _loc3_:String = param1.name;
         if(this.isGObject)
         {
            if(param1 is DisplayObjectContainer)
            {
               param1 = new GObject(param1);
               param1.name = _loc3_;
            }
         }
         else if(param1 is GObject)
         {
            param1 = param1.displayObject;
            param1.name = _loc3_;
         }
         return this._source.addChildAt(param1,param2);
      }
      
      public function getChildByName(param1:String) : *
      {
         if(this.isGObject)
         {
            return this._source.getChild(param1);
         }
         return this._source.getChildByName(param1);
      }
      
      public function getChildIndex(param1:*) : int
      {
         return this._source.getChildIndex(param1);
      }
      
      public function removeChild(param1:*) : *
      {
         return this._source.removeChild(param1);
      }
      
      public function removeChildAt(param1:int) : *
      {
         return this._source.removeChildAt(param1);
      }
      
      public function get asDisplayObjectContainer() : DisplayObjectContainer
      {
         return this._source as DisplayObjectContainer;
      }
   }
}

