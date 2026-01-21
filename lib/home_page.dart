import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> groceries = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchGroceries();
  }

  void fetchGroceries() async {
    setState(() => isLoading = true);
    final response = await supabase.from('groceries').select().order('id');
    setState(() {
      groceries = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  void showGroceryDialog({Map<String, dynamic>? item}) {
    String name = item != null ? item['name'] : '';
    int quantity = item != null ? item['quantity'] : 1;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(item != null ? "Edit Grocery" : "Add Grocery"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(labelText: "Name"),
              controller: TextEditingController(text: name),
              onChanged: (value) => name = value,
            ),
            SizedBox(height: 10),
            TextField(
              decoration: InputDecoration(labelText: "Quantity"),
              keyboardType: TextInputType.number,
              controller: TextEditingController(text: quantity.toString()),
              onChanged: (value) => quantity = int.tryParse(value) ?? 1,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:  Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 228, 179, 162),
            ),
            onPressed: () async {
              if (name.isEmpty) return;

              if (item == null) {
                await supabase.from('groceries').insert({
                  'name': name,
                  'quantity': quantity,
                });
              } else {
                await supabase.from('groceries')
                    .update({'name': name, 'quantity': quantity})
                    .eq('id', item['id']);
              }

              Navigator.pop(context);
              fetchGroceries();
            },
            child: Text(item != null ? "Update" : "Add"),
          ),
        ],
      ),
    );
  }

  void deleteGrocery(int id) async {
    await supabase.from('groceries').delete().eq('id', id);
    fetchGroceries();
  }

  void logout() async {
    await supabase.auth.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) =>  LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  Color.fromRGBO(255, 245, 240, 1),
      appBar: AppBar(
        title: Text("Grocery Manager"),
        backgroundColor: Color.fromARGB(255, 236, 187, 169),
        actions: [
          IconButton(onPressed: logout, icon: Icon(Icons.logout)),
        ],
      ),
      body: isLoading
          ?  Center(
              child: CircularProgressIndicator(
                color: Color.fromARGB(255, 230, 172, 151),
              ),
            )
          : groceries.isEmpty
          ? Center(
              child: Text(
                "No groceries yet!",
                style: TextStyle(fontSize: 18, color: Colors.brown),
              ),
            )
          : ListView.builder(
              itemCount: groceries.length,
              itemBuilder: (_, index) {
                final item = groceries[index];
                return Card(
                  margin: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  color: Colors.white,
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color.fromARGB(255, 203, 144, 123),
                      child: Icon(Icons.shopping_cart, color: Colors.white),
                    ),
                    title: Text(
                      item['name'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("Quantity: ${item['quantity']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.orange),
                          onPressed: () => showGroceryDialog(item: item),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteGrocery(item['id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color.fromARGB(255, 196, 141, 121),
        onPressed: () => showGroceryDialog(),
        child: Icon(Icons.add),
      ),
    );
  }
}
