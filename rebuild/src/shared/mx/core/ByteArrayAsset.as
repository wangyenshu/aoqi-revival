// REVIVAL: the base class of embedded data ([Embed] of a binary file), which the Flex framework
// would supply.
package mx.core
{
   import flash.utils.ByteArray;

   public class ByteArrayAsset extends ByteArray implements IFlexAsset
   {
      public function ByteArrayAsset()
      {
         super();
      }
   }
}
