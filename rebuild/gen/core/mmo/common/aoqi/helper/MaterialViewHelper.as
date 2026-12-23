// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.helper
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import mmo.common.unifiedicon.UnifiedIconLoader;
   
   public class MaterialViewHelper
   {
      
      public static const DefaultNamePre:String = "viewMaterial_";
      
      public function MaterialViewHelper()
      {
         super();
      }
      
      public static function addSingleConainerMaterialsViews(param1:GComponent, param2:Boolean = false, param3:String = "viewMaterial_", param4:Boolean = false) : void
      {
         var _loc6_:GObject = null;
         var _loc5_:int = 0;
         while(_loc5_ < param1.numChildren)
         {
            _loc6_ = param1.getChildAt(_loc5_);
            if(!(_loc6_ == null || !(_loc6_ is GComponent)))
            {
               if(_loc6_.name.indexOf(param3) == 0)
               {
                  addMaterialsViews(_loc6_ as GComponent,param3,param2);
               }
               else if(param4 && Boolean(_loc6_))
               {
                  addSingleConainerMaterialsViews(_loc6_ as GComponent,param2,param3,param4);
               }
            }
            _loc5_++;
         }
      }
      
      public static function addMaterialsViews(param1:GComponent, param2:String = "viewMaterial_", param3:Boolean = false, param4:Boolean = false) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param1.name.indexOf(param2) != 0)
         {
            return;
         }
         var _loc5_:String = param1.name.split("_").slice(1).join(":");
         var _loc6_:Number = Math.max(param1.width,param1.height) * Math.max(param1.scaleX,param1.scaleY);
         UnifiedIconLoader.setIcon(param1,_loc5_,_loc6_,param3,param4);
      }
   }
}

