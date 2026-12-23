// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.GObject;
   import flash.display.InteractiveObject;
   import flash.utils.getQualifiedClassName;
   
   public class InteractiveObjectEmulator extends DisplayObjectEmulator
   {
      
      public function InteractiveObjectEmulator(param1:*)
      {
         super(param1);
         if(param1 is InteractiveObject || param1 is GObject)
         {
            return;
         }
         throw new Error("nonsupport type " + getQualifiedClassName(param1) + " only support InteractiveObject and GObject");
      }
      
      public function get asInteractiveObject() : InteractiveObject
      {
         return this._source as InteractiveObject;
      }
      
      public function get mouseEnabled() : Boolean
      {
         if(this.isGObject)
         {
            return this.asGObject.touchable;
         }
         return this.asInteractiveObject.mouseEnabled;
      }
      
      public function set mouseEnabled(param1:Boolean) : void
      {
         if(this.isGObject)
         {
            this.asGObject.touchable = param1;
         }
         else
         {
            this.asInteractiveObject.mouseEnabled = param1;
         }
      }
   }
}

