// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.chat
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.UserMaterial;
   
   public class ChatUserMaterial extends UserMaterial
   {
      
      public function ChatUserMaterial(param1:Material, param2:int, param3:int, param4:int)
      {
         super(param1,param2,param3,param4);
      }
      
      public function bindDefinition(param1:Material) : void
      {
         if(param1 == null || param1.id != _materialId || param1.materialType != _materialType)
         {
            throw new ArgumentError("聊天物品定义与库存编号不一致");
         }
         _material = param1;
      }
   }
}

