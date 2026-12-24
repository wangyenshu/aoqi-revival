// REVIVAL: see SignalBase (a stand-in for the Ash framework's signals).
package ash.signals
{
   public class Signal0 extends SignalBase
   {
      public function Signal0()
      {
         super();
      }

      public function dispatch() : void
      {
         this.call([]);
      }
   }
}
