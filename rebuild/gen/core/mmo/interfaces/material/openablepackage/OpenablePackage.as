// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.openablepackage
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class OpenablePackage extends Material
   {
      
      private var _content:String;
      
      public function OpenablePackage(param1:int, param2:String, param3:String, param4:int, param5:String, param6:Boolean = false)
      {
         super(param1,MaterialTypes.TYPE_OPENABLE_PACK,param2,0,0,param6,param4,false,param4,param5);
         this._content = param3;
      }
      
      public function get content() : String
      {
         return this._content;
      }
      
      public function get packageItems() : Vector.<OpenablePackageItem>
      {
         var list:Vector.<OpenablePackageItem> = null;
         list = new Vector.<OpenablePackageItem>();
         this._content.split("#").forEach(function(param1:String, ... rest):void
         {
            list.push(new OpenablePackageItem(param1));
         });
         return list;
      }
      
      public function get isRandomItemPackage() : Boolean
      {
         return this.packageItems.some(function(param1:OpenablePackageItem, ... rest):Boolean
         {
            return param1.rate > 0;
         });
      }
   }
}

