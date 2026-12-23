// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.nnamecard
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface INNameCardService extends IMaterialService
   {
      
      function getNickNameCardById(param1:int) : NNameCard;
      
      function getMyNickNameCardById(param1:int) : UserNNameCard;
   }
}

