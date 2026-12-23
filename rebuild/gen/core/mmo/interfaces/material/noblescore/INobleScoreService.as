// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.noblescore
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface INobleScoreService extends IMaterialService
   {
      
      function getNobleScore(param1:int = 1) : NobleScore;
      
      function getMyNobleScore(param1:int = 1) : UserNobleScore;
      
      function getMyNobleScoreQuantity(param1:int = 1) : int;
   }
}

